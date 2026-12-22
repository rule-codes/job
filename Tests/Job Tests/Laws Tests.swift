import Foundation
import ISO_9075
import ISO_9075_Call_Level_Interface
import Job
import Job_Test_Support
import PostgreSQL
import PostgreSQL_SQL
import PostgreSQL_Test_Support
import SQLite
import SQLite_SQL
import Testing

extension Job.Laws {
    @Suite(.timeLimit(.minutes(5))) struct Integration {
        @Test func `hold on SQLite`() async {
            let found = await Job.Laws.violations { () -> SQLite.Database? in
                do {
                    return try SQLite.Database(configuration: .init())
                } catch {
                    return nil
                }
            }
            #expect(found.isEmpty, "\(found.sorted { $0.key < $1.key })")
        }

        @Test(.enabled(if: ProcessInfo.processInfo.environment["POSTGRES_HOST"] != nil), .postgreSQL(configuration: .test))
        func `hold on PostgreSQL`() async {
            let database = PostgreSQL.Test.Database.database
            let found = await Job.Laws.violations { () async -> PostgreSQL.Database? in
                do {
                    _ = try await database.execute("DROP SCHEMA public CASCADE")
                    _ = try await database.execute("CREATE SCHEMA public")
                    return database
                } catch {
                    return nil
                }
            }
            #expect(found.isEmpty, "\(found.sorted { $0.key < $1.key })")
        }
    }
}
