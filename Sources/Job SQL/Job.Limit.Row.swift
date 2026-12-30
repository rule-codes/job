public import Job_Limit
public import SQL
import SQL_Macros
public import Time

extension Job.Limit {
    @Table("limits")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let resource: String
        public let value: Int?
        @Column("decider") public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant

        public init(_ limit: Job.Limit) {
            resource = limit.resource
            value = limit.value
            by = limit.by
            at = limit.at
        }
    }
}

extension Job.Limit.Row {
    public var limit: Job.Limit { Job.Limit(resource: resource, value: value, by: by, at: at) }
}
