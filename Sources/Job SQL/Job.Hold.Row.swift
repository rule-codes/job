public import Job_Pause
public import SQL
import SQL_Macros
public import Time

extension Job.Hold {
    @Table("jobHolds")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let job: Job.Number
        @Column("session") public let by: String
        public let why: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let from: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let until: Time.Instant

        public init(_ hold: Job.Hold) {
            job = hold.job
            by = hold.by
            why = hold.why
            from = hold.from
            until = hold.until
        }
    }
}

extension Job.Hold.Row {
    public var hold: Job.Hold { Job.Hold(job: job, by: by, why: why, from: from, until: until) }
}
