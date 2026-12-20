public import SQL
import SQL_Macros
public import Time

extension Job.Question {
    @Table("ledgerQuestions")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let number: Int
        public let subject: String
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let asked: Time.Instant
        public let text: String

        public init(number: Int, subject: String, by: String, asked: Time.Instant, text: String) {
            self.number = number
            self.subject = subject
            self.by = by
            self.asked = asked
            self.text = text
        }
    }
}
