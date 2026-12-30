public import ISO_9075_3
public import SQL
import SQL_Macros
public import SQL_Migrations

extension Job {
    // UNFROZEN: a namespace without cases has no layout to fix
    public enum Schema {}
}

extension Job.Schema {
    public static func migrations<Database: ISO.`9075`.`3`.Database>(
        for database: Database.Type = Database.self
    ) -> [SQL.Migration<Database.Connection>] {
        [
            SQL.Migration(
                name: "Job 1",
                statements: [
                    #sql(#"CREATE TABLE "ledgerJobs" ("number" BIGINT NOT NULL PRIMARY KEY, "text" TEXT NOT NULL, "added" BIGINT, "opens" BIGINT)"#, as: Void.self),
                    #sql(
                        #"CREATE TABLE "ledgerAmendments" ("job" BIGINT NOT NULL, "number" BIGINT NOT NULL, "by" TEXT NOT NULL, "at" BIGINT NOT NULL, "text" TEXT NOT NULL, PRIMARY KEY ("job", "number"))"#,
                        as: Void.self
                    ),
                    #sql(
                        #"CREATE TABLE "ledgerClaims" ("job" BIGINT NOT NULL, "number" BIGINT NOT NULL, "by" TEXT NOT NULL, "claimed" BIGINT NOT NULL, "until" BIGINT NOT NULL, "released" BIGINT, "renewed" BIGINT, PRIMARY KEY ("job", "number"))"#,
                        as: Void.self
                    ),
                    #sql(#"CREATE INDEX "ledgerClaimsBy" ON "ledgerClaims" ("by", "until")"#, as: Void.self),
                    #sql(
                        #"CREATE TABLE "ledgerReports" ("job" BIGINT NOT NULL, "number" BIGINT NOT NULL, "by" TEXT NOT NULL, "at" BIGINT NOT NULL, "outcome" TEXT NOT NULL, "summary" TEXT NOT NULL, "body" TEXT NOT NULL, "waits" TEXT, "opens" BIGINT, PRIMARY KEY ("job", "number"))"#,
                        as: Void.self
                    ),
                    #sql(#"CREATE INDEX "ledgerReportsAt" ON "ledgerReports" ("at")"#, as: Void.self),
                    #sql(
                        #"CREATE TABLE "ledgerMeasures" ("job" BIGINT NOT NULL, "report" BIGINT NOT NULL, "name" TEXT NOT NULL, "value" BIGINT NOT NULL, PRIMARY KEY ("job", "report", "name"))"#,
                        as: Void.self
                    ),
                    #sql(
                        #"CREATE TABLE "ledgerQuestions" ("number" BIGINT NOT NULL PRIMARY KEY, "subject" TEXT NOT NULL, "by" TEXT NOT NULL, "asked" BIGINT NOT NULL, "text" TEXT NOT NULL)"#,
                        as: Void.self
                    ),
                    #sql(#"CREATE TABLE "ledgerWaiting" ("question" BIGINT NOT NULL, "job" BIGINT NOT NULL, PRIMARY KEY ("question", "job"))"#, as: Void.self),
                    #sql(#"CREATE INDEX "ledgerWaitingJob" ON "ledgerWaiting" ("job")"#, as: Void.self),
                    #sql(
                        #"CREATE TABLE "ledgerAnswers" ("question" BIGINT NOT NULL PRIMARY KEY, "by" TEXT NOT NULL, "at" BIGINT NOT NULL, "text" TEXT NOT NULL, "approved" BOOLEAN NOT NULL)"#,
                        as: Void.self
                    ),
                    #sql(#"CREATE TABLE "ledgerEndings" ("question" BIGINT NOT NULL PRIMARY KEY, "by" TEXT NOT NULL, "at" BIGINT NOT NULL)"#, as: Void.self),
                ]
            )
        ]
    }

    public static func migrations<Database: ISO.`9075`.`3`.Database>(
        of concepts: Set<Concept>,
        for database: Database.Type = Database.self
    ) -> [SQL.Migration<Database.Connection>] {
        Concept.allCases.filter(concepts.contains).map { concept in
            SQL.Migration(name: "Job \(concept.rawValue) 1") { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
                for statement in concept.statements { _ = try connection.execute(statement) }
            }
        }
    }

    public static func migrator<Database: ISO.`9075`.`3`.Database>(
        for database: Database.Type = Database.self,
        with concepts: Set<Concept> = []
    ) -> SQL.Migrator<Database> {
        SQL.Migrator<Database>(migrations(for: Database.self) + migrations(of: concepts, for: Database.self))
    }
}
