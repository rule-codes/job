public import Job
import Product_Macro
public import SQL
import SQL_Macros
public import Time

extension Job.Question {
    @Memberwise
    @Table("ledgerQuestions")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let number: Job.Question.Number
        public let subject: String
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let asked: Time.Instant
        public let text: String
    }
}
