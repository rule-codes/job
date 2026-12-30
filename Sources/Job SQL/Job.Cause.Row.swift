public import Job_Check
public import SQL
import SQL_Macros

extension Job.Cause {
    @Table("jobCauses")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let job: Job.Number
        public let source: String
        @Column("repository") public let subject: String
        public let rule: String
        public let inputs: String
        public let kind: String

        public init(job: Job.Number, cause: Job.Cause, kind: String? = nil) {
            self.job = job
            source = cause.source
            subject = cause.subject
            rule = cause.rule
            inputs = cause.inputs
            self.kind = kind ?? cause.rule
        }
    }
}

extension Job.Cause.Row {
    public var cause: Job.Cause { .init(source: source, subject: subject, rule: rule, inputs: inputs) }
}
