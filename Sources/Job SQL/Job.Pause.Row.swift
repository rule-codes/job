public import Job_Pause
public import SQL
import SQL_Macros
public import Time

extension Job.Pause {
    @Table("pauses")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let number: Job.Pause.Number
        public let reach: String
        public let target: String
        public let reason: String
        @Column("decider") public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let until: Time.Instant?

        public init(_ pause: Job.Pause) {
            number = pause.number
            reach = pause.reach
            target = pause.target
            reason = pause.reason
            by = pause.by
            at = pause.at
            until = pause.until
        }
    }
}

extension Job.Pause.Row {
    public var pause: Job.Pause { Job.Pause(number: number, reach: reach, target: target, reason: reason, by: by, at: at, until: until) }
}
