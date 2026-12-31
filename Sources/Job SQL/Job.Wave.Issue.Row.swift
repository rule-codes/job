public import Job_Wave
public import SQL
import SQL_Macros

extension Job.Wave.Issue {
    @Selection
    public struct Row: SQL.Table, Hashable, Sendable {
        @Column("repository") public let tracker: String
        @Column("issue") public let number: Job.Wave.Issue.Number

        public init(_ issue: Job.Wave.Issue) {
            tracker = issue.tracker
            number = issue.number
        }
    }
}

extension Job.Wave.Issue.Row {
    public var issue: Job.Wave.Issue { Job.Wave.Issue(tracker: tracker, number: number) }
}
