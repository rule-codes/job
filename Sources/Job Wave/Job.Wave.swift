public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
public import Time

extension Job {
    @Coded
    public struct Wave: JSON.Coded, Hashable, Sendable {
        public let number: Number
        public let issue: Issue
        public let title: String
        public let opened: Time.Instant
        public let closed: Time.Instant?

        public init(number: Number, issue: Issue, title: String, opened: Time.Instant, closed: Time.Instant? = nil) {
            self.number = number
            self.issue = issue
            self.title = title
            self.opened = opened
            self.closed = closed
        }
    }
}
