public import Job
public import SQL
import SQL_Macros
public import Time

extension Job.Question.Answer {
    @Table("ledgerAnswers")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let question: Job.Question.Number
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
        public let text: String
        public let approved: Bool

        public init(_ answer: Job.Question.Answer) {
            question = answer.question
            by = answer.by
            at = answer.at
            text = answer.text
            approved = answer.approved
        }
    }
}

extension Job.Question.Answer.Row {
    public var answer: Job.Question.Answer { Job.Question.Answer(question: question, by: by, at: at, text: text, approved: approved) }
}
