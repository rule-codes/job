public import SQL
import SQL_Macros
public import Time

extension Job.Amendment {
    @Table("ledgerAmendments")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let job: Int
        public let number: Int
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
        public let text: String

        public init(job: Int, number: Int, by: String, at: Time.Instant, text: String) {
            self.job = job
            self.number = number
            self.by = by
            self.at = at
            self.text = text
        }
    }
}
