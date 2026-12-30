public import Job_Wave
public import SQL
import SQL_Macros
public import Time

extension Job.Wave {
    @Table("waves")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let number: Job.Wave.Number
        public let issue: Job.Wave.Issue.Row
        public let title: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let opened: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let closed: Time.Instant?

        public init(_ wave: Job.Wave) {
            number = wave.number
            issue = Job.Wave.Issue.Row(wave.issue)
            title = wave.title
            opened = wave.opened
            closed = wave.closed
        }
    }
}

extension Job.Wave.Row {
    public var wave: Job.Wave { Job.Wave(number: number, issue: issue.issue, title: title, opened: opened, closed: closed) }
}
