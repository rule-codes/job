public import Job
public import SQL
import SQL_Macros
public import Time

extension Job {
    @Table("ledgerJobs")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let number: Job.Number
        public let text: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let added: Time.Instant?
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let opens: Time.Instant?

        public init(_ job: Job) {
            number = job.number
            text = job.text
            added = job.added
            opens = job.opens
        }
    }
}

extension Job.Row {
    public var job: Job { Job(number: number, text: text, added: added, opens: opens) }
}
