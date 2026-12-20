public import SQL
import SQL_Macros

extension Job.Question {
    @Table("ledgerWaiting")
    public struct Waiting: SQL.Table, Hashable, Sendable {
        public let question: Int
        public let job: Int

        public init(question: Int, job: Int) {
            self.question = question
            self.job = job
        }
    }
}
