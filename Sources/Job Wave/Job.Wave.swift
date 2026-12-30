public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
public import SQL
import SQL_Macros
public import Time

extension Job {
    @Table("waves")
    @Coded
    public struct Wave: SQL.Table, JSON.Coded, Hashable, Sendable {
        public let number: Number
        public let issue: Issue
        public let title: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let opened: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let closed: Time.Instant?

        public init(number: Number, issue: Issue, title: String, opened: Time.Instant, closed: Time.Instant? = nil) {
            self.number = number
            self.issue = issue
            self.title = title
            self.opened = opened
            self.closed = closed
        }
    }
}
