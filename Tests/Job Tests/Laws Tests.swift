import Foundation
import ISO_9075_2
import ISO_9075_3
import Job
import Job_Test_Support
import PostgreSQL
import PostgreSQL_SQL
import PostgreSQL_Test_Support
import SQLite
import SQLite_SQL
import Standard_Library_Extensions_Test_Support
import Testing

extension Job.Laws {
    @Suite(.hang) struct Integration {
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

        @Test(.enabled(if: ProcessInfo.processInfo.environment["POSTGRES_HOST"] != nil), .postgreSQL())
        func `hold on PostgreSQL`() async throws {
            let database = try PostgreSQL.Test.Database.database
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
