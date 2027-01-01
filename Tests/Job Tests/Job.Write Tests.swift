import Cardinal
import ISO_9075_2
import ISO_9075_3
import Job
import Job_SQL
import Job_Schema
import Job_Store
import SQL
import SQLite
import SQLite_SQL
import Standard_Library_Extensions_Test_Support
import Synchronization
import Testing
import Time

@Suite(.hang) struct `Job.Write Tests` {
    @Test func `a job is not added after the largest number, and none of its adding is kept`() async throws {
        let store = try await Self.store()
        try await Self.write(Job(number: Job.Number(.max - 1), text: "Last but one.", added: nil), in: store)
        await #expect(throws: Job.Refusal.unavailable) { try await store.ledger.add(jobs: [Job.Wanted("Last."), Job.Wanted("One too many.")]) }
        #expect(try await store.ledger.add(jobs: [Job.Wanted("Last.")]).map(\.number) == [Job.Number(.max)])
        await #expect(throws: Job.Refusal.unavailable) { try await store.ledger.add(jobs: [Job.Wanted("One too many.")]) }
    }

    @Test func `an amendment is not added after the largest number`() async throws {
        let store = try await Self.store()
        let job = try await store.ledger.add(jobs: [Job.Wanted("Write the page")])[0].number
        try await Self.write(Job.Amendment.Row(job: job, number: Job.Amendment.Number(.max), by: "writer", at: Self.moment, text: "Revise the page"), in: store)
        await #expect(throws: Job.Refusal.unavailable) { try await store.ledger.amend(job: job, by: "writer", text: "Print the page") }
        #expect(try await store.ledger.status(job: job).job.text == "Revise the page")
    }

    @Test func `a claim that would end after the last time there is is refused`() async throws {
        let last = Time.Instant(secondsSinceUnixEpoch: .max)
        let store = try await Self.store(at: last - .seconds(60))
        let job = try await store.ledger.add(jobs: [Job.Wanted("Write the page")])[0].number
        await #expect(throws: Job.Refusal.unreadable("a claim ends at a time the ledger can hold")) {
            try await store.ledger.claim(job: job, by: "writer", minutes: 2)
        }
        #expect(try await store.ledger.claim(job: job, by: "writer", minutes: 1).until == last)
    }

    @Test func `a number that another takes first is asked for again`() throws {
        let job = try Job.Write.add([Job.Wanted("Write the page")], at: Self.moment, on: Crowded(taken: 2))
        #expect(job.map(\.number) == [3])
        let question = try Job.Write.ask("tone", by: "writer", text: "Which tone?", jobs: [], at: Self.moment, on: Crowded(taken: 2))
        #expect(question.number == 3)
    }

    @Test func `a ledger in which every number is taken first is unavailable`() {
        #expect(throws: Job.Refusal.unavailable) { try Job.Write.add([Job.Wanted("Write the page")], at: Self.moment, on: Crowded(taken: .max)) }
        #expect(throws: Job.Refusal.unavailable) {
            try Job.Write.ask("tone", by: "writer", text: "Which tone?", jobs: [], at: Self.moment, on: Crowded(taken: .max))
        }
    }

    @Test func `an answer that another wrote before the question was held is seen`() {
        #expect(throws: Job.Refusal.unreadable("question 1 is answered")) {
            try Job.Write.answer(1, by: "editor", text: "No.", verdict: .rejected, at: Self.moment, on: Contested())
        }
    }
}

extension `Job.Write Tests` {
    static var moment: Time.Instant { Time.Instant(secondsSinceUnixEpoch: 1_800_000_000) }

    static func store(at now: Time.Instant = moment) async throws -> Job.Store<SQLite.Database> {
        let store = Job.Store(try SQLite.Database(configuration: .init()), now: { now })
        try await store.install()
        return store
    }

    static func write(_ job: Job, in store: Job.Store<SQLite.Database>) async throws {
        try await store.database.write(lifting: Job.Refusal.self) { c throws(Job.Refusal) in
            try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Row.insert { Job.Row(job) }.execute(c) }
        }
    }

    static func write(_ row: Job.Amendment.Row, in store: Job.Store<SQLite.Database>) async throws {
        try await store.database.write(lifting: Job.Refusal.self) { c throws(Job.Refusal) in
            try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Amendment.Row.insert { row }.execute(c) }
        }
    }
}

private struct Plain: ISO.`9075`.`2`.Dialect {
    func placeholder(_ position: Ordinal) -> String { "?" }
}

private final class Contested: ISO.`9075`.`3`.Connection {
    let dialect = Plain()
    let held = Mutex(false)

    func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal {
        held.withLock { $0 = true }
        return 1
    }

    func fetchAll<Value>(
        _ statement: ISO.`9075`.`2`.Rendering,
        decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
    ) throws(ISO.`9075`.`3`.Error) -> [Value] {
        let question = SQL.Row(["number": .int(1), "subject": .text("tone"), "by": .text("writer"), "asked": .int(1), "text": .text("Which tone?"), "key": .int(1)])
        let answer = SQL.Row(["question": .int(1), "by": .text("owner"), "at": .int(2), "text": .text("Yes."), "approved": .bool(true)])
        if statement.sql.contains("ledgerAnswers") { return held.withLock { $0 } ? [try decode(answer)] : [] }
        return statement.sql.contains("ledgerQuestions") ? [try decode(question)] : []
    }
}

private final class Crowded: ISO.`9075`.`3`.Connection {
    let dialect = Plain()
    let taken: Int64
    let asked = Mutex<Int64>(0)

    init(taken: Int64) { self.taken = taken }

    func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal { asked.withLock { $0 > taken ? 1 : 0 } }

    func fetchAll<Value>(
        _ statement: ISO.`9075`.`2`.Rendering,
        decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
    ) throws(ISO.`9075`.`3`.Error) -> [Value] {
        let largest = asked.withLock { asked in
            defer { asked += 1 }
            return asked
        }
        return [try decode(SQL.Row(["number": .int(largest)]))]
    }
}
