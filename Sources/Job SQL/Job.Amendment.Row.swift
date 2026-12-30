public import Job
import Product_Macro
public import SQL
import SQL_Macros
public import Time

extension Job.Amendment {
    @Memberwise
    @Table("ledgerAmendments")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let job: Job.Number
        public let number: Job.Amendment.Number
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
        public let text: String
    }
}
