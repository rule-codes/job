public import Job
public import Job_Schema
import Job_Store
public import Time_Test_Support

extension Job {
    public enum Laws {}
}

extension Job.Laws {
    public typealias Law<Database: ISO.`9075`.`3`.Database> = @Sendable (Fixture<Database>, inout Found) async throws(Job.Refusal) -> Void

    public static var start: Time.Instant { .init(secondsSinceUnixEpoch: 1_800_000_000) }

    public static func violations<Database: ISO.`9075`.`3`.Database>(
        of make: @escaping @Sendable () async -> Database?
    ) async -> [String: [String]] {
        var found: [String: [String]] = [:]
        for (rule, law) in all(of: Database.self) {
            let violations = await run(law, installing: rule != "J20" ? [] : nil, on: make)
            if !violations.isEmpty { found[rule] = violations }
        }
        for (rule, law) in concepts(of: Database.self) {
            let violations = await run(law, installing: Set(Job.Schema.Concept.allCases), on: make)
            if !violations.isEmpty { found[rule] = violations }
        }
        return found
    }

    public static func all<Database: ISO.`9075`.`3`.Database>(of database: Database.Type = Database.self) -> [(rule: String, law: Law<Database>)] {
        [
            ("J1", J1), ("J2", J2), ("J3", J3), ("J4", J4), ("J5", J5), ("J6", J6), ("J7", J7),
            ("J8", J8), ("J9", J9), ("J10", J10), ("J11", J11), ("J12", J12), ("J13", J13), ("J14", J14),
            ("J15", J15), ("J16", J16), ("J17", J17), ("J18", J18), ("J19", J19), ("J20", J20), ("J21", J21), ("J22", J22), ("J23", J23),
        ]
    }

    public static func concepts<Database: ISO.`9075`.`3`.Database>(of database: Database.Type = Database.self) -> [(rule: String, law: Law<Database>)] {
        [("J24", J24), ("J25", J25), ("J26", J26), ("J27", J27), ("J28", J28), ("J29", J29), ("J30", J30)]
    }

    static func run<Database: ISO.`9075`.`3`.Database>(
        _ law: Law<Database>,
        installing concepts: Set<Job.Schema.Concept>?,
        on make: @Sendable () async -> Database?
    ) async -> [String] {
        guard let database = await make() else { return ["no database could be made"] }
        let clock = Clock(start)
        let store = Job.Store(database, now: { clock.now })
        if let concepts {
            do throws(SQL.Migrator<Database>.Error) {
                try await store.install(with: concepts)
            } catch {
                return ["the schema did not install: \(error)"]
            }
        }
        var found = Found()
        do throws(Job.Refusal) {
            try await law(Fixture(store: store, clock: clock), &found)
            return found.list
        } catch {
            return ["refused: \(error)"]
        }
    }
}
