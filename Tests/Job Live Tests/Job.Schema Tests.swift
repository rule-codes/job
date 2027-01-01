import ISO_9075_11
import Job
import Job_Schema
import Job_Test_Support
import PostgreSQL
import PostgreSQL_SQL
import PostgreSQL_Test_Support
import SQL
import SQL_Migrations
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Job.Schema Tests` {
    @Test(.postgreSQL())
    func `a fresh PostgreSQL database holds the tables the ledger reads and writes`() async throws {
        let database = try PostgreSQL.Test.Database.database
        _ = try await database.execute("DROP SCHEMA public CASCADE")
        _ = try await database.execute("CREATE SCHEMA public")
        try await Job.Schema.migrator(for: PostgreSQL.Database.self).migrate(database)
        let migrated = try await database.schema().tables.filter { $0.name != "_sql_migrations" }
        #expect(Job.Schema.Shape.sorted(migrated) == Job.Schema.Shape.declared)
    }
}
