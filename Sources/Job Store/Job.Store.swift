public import ISO_9075_3
public import Job
import Job_SQL
public import Job_Schema
public import SQL
public import SQL_Migrations
public import Time

extension Job {
    public struct Store<Database: ISO.`9075`.`3`.Database>: Sendable {
        public let database: Database
        public let now: @Sendable () -> Time.Instant

        public init(_ database: Database, now: @escaping @Sendable () -> Time.Instant) {
            self.database = database
            self.now = now
        }
    }
}

extension Job.Store {
    public func install(with concepts: Set<Job.Schema.Concept> = []) async throws(SQL.Migrator<Database>.Error) {
        try await Job.Schema.migrator(for: Database.self, with: concepts).migrate(database)
    }

    func write<Value: Sendable>(
        _ body: @escaping @Sendable (borrowing Database.Connection, Time.Instant) throws(Job.Refusal) -> Value
    ) async throws(Job.Refusal) -> Value {
        let moment = now()
        return try await database.write(lifting: Job.Refusal.self) { connection throws(Job.Refusal) in try body(connection, moment) }
    }

    func read<Value: Sendable>(
        _ body: @escaping @Sendable (borrowing Database.Connection, Time.Instant) throws(Job.Refusal) -> Value
    ) async throws(Job.Refusal) -> Value {
        let moment = now()
        return try await database.read(lifting: Job.Refusal.self) { connection throws(Job.Refusal) in try body(connection, moment) }
    }
}

extension Job.Store {
    public var ledger: Job.Ledger {
        return Job.Ledger(
            add: { i throws(Job.Refusal) in try await write { c, m throws(Job.Refusal) in try Job.Write.add(i.jobs, at: m, on: c) } },
            amend: { i throws(Job.Refusal) in try await write { c, m throws(Job.Refusal) in try Job.Write.amend(i.job, by: i.by, text: i.text, at: m, on: c) } },
            claim: { i throws(Job.Refusal) in try await write { c, m throws(Job.Refusal) in try Job.Write.claim(i.job, by: i.by, minutes: i.minutes, at: m, on: c) } },
            release: { i throws(Job.Refusal) in try await write { c, m throws(Job.Refusal) in try Job.Write.release(i.job, by: i.by, at: m, on: c) } },
            report: { i throws(Job.Refusal) in
                try await write { c, m throws(Job.Refusal) in
                    try Job.Write.report(i.job, by: i.by, outcome: i.outcome, summary: i.summary, body: i.body, measures: i.measures, waits: i.waits, at: m, on: c)
                }
            },
            ask: { i throws(Job.Refusal) in try await write { c, m throws(Job.Refusal) in try Job.Write.ask(i.subject, by: i.by, text: i.text, jobs: i.jobs, at: m, on: c) } },
            name: { i throws(Job.Refusal) in try await write { c, m throws(Job.Refusal) in try Job.Write.name(i.question, jobs: i.jobs, at: m, on: c) } },
            answer: { i throws(Job.Refusal) in
                try await write { c, m throws(Job.Refusal) in try Job.Write.answer(i.question, by: i.by, text: i.text, verdict: i.approved ? .accepted : .rejected, at: m, on: c) }
            },
            end: { i throws(Job.Refusal) in try await write { c, m throws(Job.Refusal) in try Job.Write.end(i.question, by: i.by, at: m, on: c) } },
            restate: { i throws(Job.Refusal) in try await write { c, _ throws(Job.Refusal) in try Job.Write.restate(i.question, text: i.text, on: c) } },
            status: { i throws(Job.Refusal) in try await read { c, m throws(Job.Refusal) in try Job.Read.status(i.job, at: m, on: c) } },
            jobs: { i throws(Job.Refusal) in
                try await read { c, m throws(Job.Refusal) in
                    try Job.Read.jobs(numbers: i.numbers, standings: i.standings, before: i.before, limit: i.limit, at: m, on: c)
                }
            },
            amendments: { i throws(Job.Refusal) in try await read { c, _ throws(Job.Refusal) in try Job.Read.amendments(of: i.job, after: i.after, limit: i.limit, on: c) } },
            claims: { i throws(Job.Refusal) in try await read { c, _ throws(Job.Refusal) in try Job.Read.claims(of: i.job, after: i.after, limit: i.limit, on: c) } },
            reports: { i throws(Job.Refusal) in try await read { c, _ throws(Job.Refusal) in try Job.Read.reports(of: i.job, after: i.after, limit: i.limit, on: c) } },
            question: { i throws(Job.Refusal) in try await read { c, _ throws(Job.Refusal) in try Job.Read.question(i.number, on: c) } },
            questions: { i throws(Job.Refusal) in
                try await read { c, m throws(Job.Refusal) in try Job.Read.questions(settled: i.open ? .excluded : .included, after: i.after, limit: i.limit, at: m, on: c) }
            }
        )
    }
}
