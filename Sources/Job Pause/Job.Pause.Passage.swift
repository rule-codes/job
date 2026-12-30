public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
import Product_Macro
public import SQL
import SQL_Macros
public import Time

extension Job.Pause {
    @Memberwise
    @Table("pausePassages")
    @Coded
    public struct Passage: SQL.Table, JSON.Coded, Hashable, Sendable {
        public let pause: Job.Pause.Number
        public let job: Job.Number
        @Column("session") public let by: String
        public let why: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
    }
}
