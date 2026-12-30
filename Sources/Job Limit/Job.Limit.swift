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
    @Table("limits")
    @Coded
    public struct Limit: SQL.Table, JSON.Coded, Hashable, Sendable {
        public let resource: String
        public let value: Int?
        @Column("decider") public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
    }
}
