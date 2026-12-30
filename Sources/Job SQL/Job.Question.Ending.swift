public import Job
public import SQL
import SQL_Macros
public import Time

extension Job.Question {
    @Table("ledgerEndings")
    public struct Ending: SQL.Table, Hashable, Sendable {
        public let question: Job.Question.Number
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant

        public init(question: Job.Question.Number, by: String, at: Time.Instant) {
            self.question = question
            self.by = by
            self.at = at
        }
    }
}
