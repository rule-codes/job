public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
import Product_Macro
public import SQL
import SQL_Macros
public import Time

extension Job {
    @Memberwise
    @Table("jobHolds")
    @Coded
    public struct Hold: SQL.Table, JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        @Column("session") public let by: String
        public let why: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let from: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let until: Time.Instant
    }
}
