public import Job
public import SQL
import SQL_Macros

extension Job.Question {
    @Table("ledgerWaiting")
    public struct Waiting: SQL.Table, Hashable, Sendable {
        public let question: Job.Question.Number
        public let job: Job.Number

        public init(question: Job.Question.Number, job: Job.Number) {
            self.question = question
            self.job = job
        }
    }
}
