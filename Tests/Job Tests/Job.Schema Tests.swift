import Foundation
import ISO_9075_11
import Job
import Job_Check
import Job_Follow
import Job_Limit
import Job_Pause
import Job_SQL
import Job_Schema
import Job_Wave
import PostgreSQL
import PostgreSQL_SQL
import PostgreSQL_Test_Support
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
        #expect(Self.sorted(migrated) == Self.sorted(Self.declared + Self.concepts))
    }

    @Test func `a fresh SQLite database holds the tables the ledger reads and writes`() async throws {
        let database = try SQLite.Database()
        try await Job.Schema.migrator(for: SQLite.Database.self).migrate(database)
        let migrated = try await database.schema().tables.filter { $0.name != "_sql_migrations" }
        #expect(Self.sorted(migrated) == Self.declared)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["POSTGRES_HOST"] != nil), .postgreSQL())
    func `a fresh PostgreSQL database holds the tables the ledger reads and writes`() async throws {
        let database = try PostgreSQL.Test.Database.database
        _ = try await database.execute("DROP SCHEMA public CASCADE")
        _ = try await database.execute("CREATE SCHEMA public")
        try await Job.Schema.migrator(for: PostgreSQL.Database.self).migrate(database)
        let migrated = try await database.schema().tables.filter { $0.name != "_sql_migrations" }
        #expect(Self.sorted(migrated) == Self.declared)
    }
}

extension `Job.Schema Tests` {
    struct Table: Equatable, CustomStringConvertible {
        let name: String
        let columns: [Column]

        var description: String {
            (["TABLE \(name)"] + columns.map { "  \($0.name)\($0.nullable ? "" : " NOT NULL")" }).joined(separator: "\n")
        }
    }

    struct Column: Equatable {
        let name: String
        let nullable: Bool
    }

    static var declared: [Table] {
        sorted([
            table(of: Job.Row.self),
            table(of: Job.Amendment.Row.self),
            table(of: Job.Claim.Row.self),
            table(of: Job.Report.Row.self),
            table(of: Job.Measure.Row.self),
            table(of: Job.Question.Row.self),
            table(of: Job.Question.Waiting.self),
            table(of: Job.Question.Answer.Row.self),
            table(of: Job.Question.Ending.self),
        ])
    }

    static var concepts: [Table] {
        let limits = table(of: Job.Limit.Row.self)
        return [
            Table(name: limits.name, columns: limits.columns + [Column(name: "bound", nullable: true)]),
            table(of: Job.Pause.Row.self),
            table(of: Job.Pause.Passage.Row.self),
            table(of: Job.Hold.Row.self),
            table(of: Job.Follow.Declaration.self),
            table(of: Job.Follow.self),
            table(of: Job.Cause.Row.self),
            table(of: Job.Wave.Row.self),
        ]
    }

    static func table<Record: SQL.Table>(of record: Record.Type) -> Table {
        Table(
            name: Record.primary.name,
            columns: Record.Definition.all.map { column in
                Column(name: column.name, nullable: column.keyPath.map { type(of: $0).valueType is any Wrapping.Type } ?? true)
            }
        )
    }

    static func sorted(_ tables: [ISO.`9075`.`11`.Schema.Table]) -> [Table] {
        sorted(tables.map { Table(name: $0.name, columns: $0.columns.map { Column(name: $0.name, nullable: $0.nullable) }) })
    }

    static func sorted(_ tables: [Table]) -> [Table] {
        tables.map { Table(name: $0.name, columns: $0.columns.sorted { $0.name < $1.name }) }.sorted { $0.name < $1.name }
    }
}

private protocol Wrapping {}

extension Optional: Wrapping {}
