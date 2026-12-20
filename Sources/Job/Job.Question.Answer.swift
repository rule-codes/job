public import SQL
import SQL_Macros
public import Time

extension Job.Question {
    @Table("ledgerAnswers")
    public struct Answer: SQL.Table, Hashable, Sendable {
        public let question: Int
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
        public let text: String
        public let approved: Bool

        public init(question: Int, by: String, at: Time.Instant, text: String, approved: Bool) {
            self.question = question
            self.by = by
            self.at = at
            self.text = text
            self.approved = approved
        }
    }
}
