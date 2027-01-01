import Byte
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import JSON
import Job
import Job_API
import Job_Store
import Model_Context_Protocol_Interface
import Model_Context_Protocol_Server
import SQLite
import SQLite_SQL
import Standard_Library_Extensions_Test_Support
import Testing
import Time

@Suite(.hang) struct `Job.Ledger API Tests` {
    @Test func `each read sent through the transport equals the store's answer called directly`() async throws {
        let store = Job.Store(try SQLite.Database(configuration: .init()), now: { Time.Instant(secondsSinceUnixEpoch: 1_800_000_000) })
        try await store.install()
        let ledger = store.ledger
        let jobs = try await ledger.add(jobs: [Job.Wanted("Write the page"), Job.Wanted("Revise the page")])
        _ = try await ledger.claim(job: jobs[0].number, by: "writer", minutes: 60)
        _ = try await ledger.report(job: jobs[1].number, by: "writer", outcome: .done, summary: "A draft", body: "The text.", measures: [], waits: nil)
        let question = try await ledger.ask(subject: "tone", by: "writer", text: "Which tone?", jobs: [jobs[0].number])
        for job in jobs.map(\.number) + [99] {
            #expect(await HTTP.Law.answers(Job.Ledger.Status.self, .init(job: job), as: ledger))
            #expect(await HTTP.Law.answers(Job.Ledger.Claims.self, .init(job: job, after: nil, limit: 5), as: ledger))
            #expect(await HTTP.Law.answers(Job.Ledger.Reports.self, .init(job: job, after: nil, limit: 5), as: ledger))
            #expect(await HTTP.Law.answers(Job.Ledger.Amendments.self, .init(job: job, after: nil, limit: 5), as: ledger))
        }
        #expect(await HTTP.Law.answers(Job.Ledger.Jobs.self, .init(numbers: nil, standings: nil, before: nil, limit: 1), as: ledger))
        #expect(await HTTP.Law.answers(Job.Ledger.Jobs.self, .init(numbers: jobs.map(\.number), standings: [.held, .done], before: nil, limit: 5), as: ledger))
        #expect(await HTTP.Law.answers(Job.Ledger.Question.self, .init(number: question.number), as: ledger))
        #expect(await HTTP.Law.answers(Job.Ledger.Questions.self, .init(open: true, after: nil, limit: 1), as: ledger))
    }

    @Test func `every operation of the ledger is one tool, named as the operation`() throws {
        let store = Job.Store(try SQLite.Database(configuration: .init()), now: { Time.Instant(secondsSinceUnixEpoch: 1_800_000_000) })
        let names = ModelContextProtocol.Server.Tool.tools(of: store.ledger).map(\.definition.name)
        #expect(
            names == ["add", "amend", "claim", "release", "report", "ask", "name", "answer", "end", "restate", "status", "jobs", "amendments", "claims", "reports", "question", "questions"]
        )
    }

    @Test func `a status carries the newest report with its measures`() async throws {
        let store = Job.Store(try SQLite.Database(configuration: .init()), now: { Time.Instant(secondsSinceUnixEpoch: 1_800_000_000) })
        try await store.install()
        let ledger = store.ledger
        let job = try await ledger.add(jobs: [Job.Wanted("Write the page")])[0].number
        _ = try await ledger.claim(job: job, by: "writer", minutes: 60)
        let report = try await ledger.report(job: job, by: "writer", outcome: .done, summary: "A draft", body: "", measures: [Job.Measure(name: "pages", value: 2)], waits: nil)
        #expect(try await ledger.status(job: job).latest == report)
        #expect(report.measures == [Job.Measure(name: "pages", value: 2)])
    }

    @Test func `a question that no job waits on has no jobs`() async throws {
        let store = Job.Store(try SQLite.Database(configuration: .init()), now: { Time.Instant(secondsSinceUnixEpoch: 1_800_000_000) })
        try await store.install()
        let ledger = store.ledger
        let question = try await ledger.ask(subject: "tone", by: "writer", text: "Which tone?", jobs: [])
        #expect(try await ledger.question(number: question.number).jobs.isEmpty)
    }

    @Test func `a released claim holds until its release`() {
        let claimed = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)
        let claim = Job.Claim(job: 1, number: 1, by: "writer", claimed: claimed, until: claimed + .seconds(60), released: claimed + .seconds(10))
        #expect(claim.holds(at: claimed + .seconds(9)))
        #expect(!claim.holds(at: claimed + .seconds(10)))
    }

    @Test func `a refusal says what it refuses`() {
        #expect(Job.Refusal.notFound.description == "not held by the ledger")
        #expect(Job.Refusal.held(by: "writer", until: Time.Instant(secondsSinceUnixEpoch: 1)).description == "held by writer until 1 (seconds since 1970)")
        #expect(Job.Refusal.unreadable("why").description == "why")
        #expect(Job.Refusal.unavailable.description.hasSuffix("try again"))
    }

    @Test(arguments: [
        (Job.Refusal.notFound, #"{"refusal":"notFound","by":null,"until":null,"reason":null}"#, #"{"refusal":"notFound"}"#),
        (.held(by: "writer", until: Time.Instant(secondsSinceUnixEpoch: 1)), #"{"refusal":"held","by":"writer","until":1,"reason":null}"#, #"{"refusal":"held","by":"writer","until":1}"#),
        (.unreadable("why"), #"{"refusal":"unreadable","by":null,"until":null,"reason":"why"}"#, #"{"refusal":"unreadable","reason":"why"}"#),
        (.unavailable, #"{"refusal":"unavailable","by":null,"until":null,"reason":null}"#, #"{"refusal":"unavailable"}"#),
    ])
    func `a refusal is sent whole, and read back also without its empty members`(refusal: Job.Refusal, text: String, short: String) throws {
        var sent: [UInt8] = []
        try Job.Refusal.coder.serialize(refusal, into: &sent)
        #expect(String(decoding: sent, as: UTF8.self) == text)
        #expect(try Job.Refusal(jsonString: text) == refusal)
        #expect(try Job.Refusal(jsonString: short) == refusal)
    }

    @Test func `a transport failure is an unavailable ledger and an unreadable request is said to be one`() {
        struct Broken: Swift.Error {}
        #expect(Job.Refusal.unreachable(Broken()) == .unavailable)
        #expect(Job.Refusal.unreadable(HTTP.Router.Error.mismatch) == .unreadable("the request is not one the ledger reads"))
    }

    @Test func `a refusal's shape names its members`() {
        #expect(Job.Refusal.Coder().shape != .any)
    }

    @Test func `a refusal reads back from its JSON`() throws {
        for refusal: Job.Refusal in [.notFound, .held(by: "writer", until: Time.Instant(secondsSinceUnixEpoch: 1)), .unreadable("why"), .unavailable] {
            #expect(try Job.Refusal.deserialize(refusal.json) == refusal)
        }
    }

    @Test func `a refusal of an unknown kind does not read`() {
        #expect(throws: JSON.Error.typeMismatch(expected: "a refusal of the ledger", got: "lost")) { try Job.Refusal.deserialize(["refusal": "lost"] as JSON) }
    }

    @Test(arguments: [
        Job.Refusal.unreadable(""), .unreadable("\u{0}\u{1F}\"\\/\n\u{7F}\u{80}\u{2028}é漢\u{10FFFF}"), .unreadable(String(repeating: "é\n", count: 1000)),
        .held(by: "é", until: Time.Instant(secondsSinceUnixEpoch: .min)), .held(by: "", until: Time.Instant(secondsSinceUnixEpoch: .max)),
    ])
    func `a refusal reads back whatever text and moment it holds`(refusal: Job.Refusal) throws {
        #expect(try Self.read(Self.written(refusal)) == refusal)
    }

    @Test func `a refusal that breaks off is not read, and one with a wrong byte is read or refused`() throws {
        let whole = try Self.written(.held(by: "é\n", until: Time.Instant(secondsSinceUnixEpoch: 1)))
        for end in whole.indices {
            #expect(throws: JSON.Error.self) { try Self.read(Array(whole[..<end])) }
            for wrong: UInt8 in [0x00, 0x22, 0x5C, 0x7B, 0x80, 0xC3, 0xFF] {
                var broken = whole
                broken[end] = Byte(wrong)
                let read = Result { () throws(JSON.Error) in try Self.read(broken) }
                if case .success(let refusal) = read, case .held = refusal { continue }
                #expect(throws: JSON.Error.self, "byte \(wrong) at \(end) makes another refusal") { try read.get() }
            }
        }
    }
}

extension `Job.Ledger API Tests` {
    static func written(_ refusal: Job.Refusal) throws(JSON.Error) -> [Byte] {
        var bytes: [UInt8] = []
        try Job.Refusal.coder.serialize(refusal, into: &bytes)
        return bytes.map { Byte($0) }
    }

    static func read(_ bytes: [Byte]) throws(JSON.Error) -> Job.Refusal { try Job.Refusal.coder.parse(bytes.span) }
}
