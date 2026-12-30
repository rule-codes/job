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
    @Table("pauses")
    @Coded
    public struct Pause: SQL.Table, JSON.Coded, Hashable, Sendable {
        public let number: Number
        public let reach: String
        public let target: String
        public let reason: String
        @Column("decider") public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let until: Time.Instant?
    }
}

extension Job.Pause {
    public func stands(at moment: Time.Instant) -> Bool { at <= moment && until.map { moment < $0 } ?? true }
}
