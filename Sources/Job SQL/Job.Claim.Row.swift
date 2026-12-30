public import Job
public import SQL
import SQL_Macros
public import Time

extension Job.Claim {
    @Table("ledgerClaims")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let job: Job.Number
        public let number: Job.Claim.Number
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let claimed: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let until: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let released: Time.Instant?
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let renewed: Time.Instant?

        public init(_ claim: Job.Claim) {
            job = claim.job
            number = claim.number
            by = claim.by
            claimed = claim.claimed
            until = claim.until
            released = claim.released
            renewed = claim.renewed
        }
    }
}

extension Job.Claim.Row {
    public var claim: Job.Claim { Job.Claim(job: job, number: number, by: by, claimed: claimed, until: until, released: released, renewed: renewed) }
}
