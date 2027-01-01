import Foundation
import ISO_9075_11
import Job
import Job_Schema
import Job_Test_Support
import SQL
import SQL_Migrations
import SQL_Test_Support
import SQLite
import SQLite_SQL
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Job.Schema Tests` {
    @Test func `the lock names every migration in the order it runs, and none has changed since`() async throws {
        let root = String(#filePath).split(separator: "/", omittingEmptySubsequences: false).dropLast(3).joined(separator: "/")
        let locked = try String(contentsOfFile: "\(root)/Sources/Job Schema/Migrations.lock", encoding: .utf8)
        let migrator = Job.Schema.migrator(for: SQL.Recording.self, with: Set(Job.Schema.Concept.allCases))
        let violations = try await SQL_Test_Support::Laws.violations(of: migrator, locked: locked)
        let lock = try await SQL_Test_Support::Laws.lock(of: migrator)
        #expect(violations.isEmpty, "Migrations.lock should read:\n\(lock)")
    }

    @Test func `a fresh SQLite database holds the tables of every concept`() async throws {
        let database = try SQLite.Database()
        try await Job.Schema.migrator(for: SQLite.Database.self, with: Set(Job.Schema.Concept.allCases)).migrate(database)
        let migrated = try await database.schema().tables.filter { $0.name != "_sql_migrations" }
        #expect(Job.Schema.Shape.sorted(migrated) == Job.Schema.Shape.sorted(Job.Schema.Shape.declared + Job.Schema.Shape.concepts))
    }

    @Test func `a fresh SQLite database holds the tables the ledger reads and writes`() async throws {
        let database = try SQLite.Database()
        try await Job.Schema.migrator(for: SQLite.Database.self).migrate(database)
        let migrated = try await database.schema().tables.filter { $0.name != "_sql_migrations" }
        #expect(Job.Schema.Shape.sorted(migrated) == Job.Schema.Shape.declared)
    }
}
