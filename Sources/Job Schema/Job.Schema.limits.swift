public import ISO_9075_2
public import Job

extension Job.Schema {
    public static var limits: ISO.`9075`.`2`.Fragment {
        #"CREATE TABLE "limits" ("resource" TEXT NOT NULL, "bound" BIGINT, "value" BIGINT, "decider" TEXT NOT NULL, "at" BIGINT NOT NULL)"#
    }

    public static var pauses: ISO.`9075`.`2`.Fragment {
        #"CREATE TABLE "pauses" ("number" BIGINT NOT NULL PRIMARY KEY, "reach" TEXT NOT NULL, "target" TEXT NOT NULL, "reason" TEXT NOT NULL, "decider" TEXT NOT NULL, "at" BIGINT NOT NULL, "until" BIGINT)"#
    }

    public static var passages: ISO.`9075`.`2`.Fragment {
        #"CREATE TABLE "pausePassages" ("pause" BIGINT NOT NULL, "job" BIGINT NOT NULL, "session" TEXT NOT NULL, "why" TEXT NOT NULL, "at" BIGINT NOT NULL, PRIMARY KEY ("pause", "job", "session", "at"))"#
    }

    public static var holds: ISO.`9075`.`2`.Fragment {
        #"CREATE TABLE "jobHolds" ("job" BIGINT NOT NULL, "session" TEXT NOT NULL, "why" TEXT NOT NULL, "from" BIGINT NOT NULL, "until" BIGINT NOT NULL, PRIMARY KEY ("job", "session", "from"))"#
    }

    public static var declarations: ISO.`9075`.`2`.Fragment {
        #"CREATE TABLE "jobDeclarations" ("job" BIGINT NOT NULL, "number" BIGINT NOT NULL, "session" TEXT NOT NULL, "at" BIGINT NOT NULL, PRIMARY KEY ("job", "number"))"#
    }

    public static var follows: ISO.`9075`.`2`.Fragment {
        #"CREATE TABLE "follows" ("job" BIGINT NOT NULL, "declaration" BIGINT NOT NULL, "earlier" BIGINT NOT NULL, PRIMARY KEY ("job", "declaration", "earlier"))"#
    }

    public static var causes: [ISO.`9075`.`2`.Fragment] {
        [
            #"CREATE TABLE "jobCauses" ("job" BIGINT NOT NULL, "source" TEXT NOT NULL, "repository" TEXT NOT NULL, "rule" TEXT NOT NULL, "inputs" TEXT NOT NULL, PRIMARY KEY ("job", "repository", "rule"))"#,
            #"CREATE INDEX "jobCausesCause" ON "jobCauses" ("source", "repository", "rule")"#,
        ]
    }

    public static var kinds: [ISO.`9075`.`2`.Fragment] {
        [
            #"ALTER TABLE "jobCauses" ADD COLUMN "kind" TEXT NOT NULL DEFAULT ''"#,
            #"CREATE INDEX "jobCausesKind" ON "jobCauses" ("kind", "job")"#,
        ]
    }

    public static var waves: ISO.`9075`.`2`.Fragment {
        #"CREATE TABLE "waves" ("number" BIGINT NOT NULL PRIMARY KEY, "repository" TEXT NOT NULL, "issue" BIGINT NOT NULL, "title" TEXT NOT NULL, "opened" BIGINT NOT NULL, "closed" BIGINT)"#
    }
}
