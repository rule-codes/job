public import Cardinal
public import ISO_9075_Call_Level_Interface
public import Job
public import Job_Store
import SQL
public import Time

extension Job.Laws {
    public struct Fixture<Database: ISO.`9075`.Database>: Sendable {
        public let store: Job.Store<Database>
        public let clock: Clock

        public init(store: Job.Store<Database>, clock: Clock) {
            self.store = store
            self.clock = clock
        }
    }
}

extension Job.Laws.Fixture {
    public var ledger: Job.Ledger { store.ledger }

    public var database: Database { store.database }

    public var now: Time.Instant { clock.now }

    public func advance(minutes: Int64) { clock.advance(seconds: minutes * 60) }

    public func refusal<T>(_ body: () async throws(Job.Refusal) -> T) async -> Job.Refusal? {
        do throws(Job.Refusal) {
            _ = try await body()
            return nil
        } catch {
            return error
        }
    }

    public func result<T>(_ body: () async throws(Job.Refusal) -> T) async -> Result<T, Job.Refusal> {
        do throws(Job.Refusal) {
            return .success(try await body())
        } catch {
            return .failure(error)
        }
    }

    public func refuses<T>(_ body: () async throws(Job.Refusal) -> T) async -> Bool { await refusal(body) != nil }

    public func reinstall() async -> Bool {
        do {
            try await store.install()
            return true
        } catch {
            return false
        }
    }

    @discardableResult
    public func job(_ text: String = "Do the work.", opens: Time.Instant? = nil) async throws(Job.Refusal) -> Job {
        guard let job = try await ledger.add(jobs: [Job.Wanted(text, opens: opens)]).first else { throw .notFound }
        return job
    }

    @discardableResult
    public func claim(_ job: Job.Number, _ by: String = "one", minutes: Cardinal? = nil) async throws(Job.Refusal) -> Job.Claim {
        try await ledger.claim(job: job, by: by, minutes: minutes)
    }

    @discardableResult
    public func report(
        _ job: Job.Number,
        _ outcome: Job.Report.Outcome,
        by: String = "one",
        summary: String = "Did it.",
        measures: [Job.Measure] = [],
        waits: Job.Report.Waits? = nil
    ) async throws(Job.Refusal) -> Job.Report {
        try await ledger.report(job: job, by: by, outcome: outcome, summary: summary, body: "", measures: measures, waits: waits)
    }

    @discardableResult
    public func ask(_ jobs: [Job.Number] = [], by: String = "one", text: String = "Which?") async throws(Job.Refusal) -> Job.Question {
        try await ledger.ask(subject: "question", by: by, text: text, jobs: jobs)
    }

    public func status(_ job: Job.Number) async throws(Job.Refusal) -> Job.Status {
        try await ledger.status(job: job)
    }

    public func amendments(_ job: Job.Number) async throws(Job.Refusal) -> [Job.Amendment] {
        try await ledger.amendments(job: job, after: nil, limit: 100).rows
    }

    public func claims(_ job: Job.Number) async throws(Job.Refusal) -> [Job.Claim] {
        try await ledger.claims(job: job, after: nil, limit: 100).rows
    }

    public func reports(_ job: Job.Number) async throws(Job.Refusal) -> [Job.Report] {
        try await ledger.reports(job: job, after: nil, limit: 100).rows
    }

    func rows<Table: SQL.Table>(of table: Table.Type) async throws(Job.Refusal) -> Int {
        try await database.read(lifting: Job.Refusal.self) { c throws(Job.Refusal) in
            try Job.Refusal.database { () throws(ISO.`9075`.Error) in Int(clamping: try Table.all.fetch.count(c)) }
        }
    }
}
