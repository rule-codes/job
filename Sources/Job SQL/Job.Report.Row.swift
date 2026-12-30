public import Job
public import SQL
import SQL_Macros
public import Time

extension Job.Report {
    @Table("ledgerReports")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let job: Job.Number
        public let number: Job.Report.Number
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
        @Column(as: Outcome.RawRepresentation.self) public let outcome: Outcome
        public let summary: String
        public let body: String
        public let waits: String?
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let opens: Time.Instant?

        public init(_ report: Job.Report) {
            job = report.job
            number = report.number
            by = report.by
            at = report.at
            outcome = report.outcome
            summary = report.summary
            body = report.body
            switch report.waits {
            case .date(let moment): (waits, opens) = (nil, moment)
            case let other: (waits, opens) = (other?.description, nil)
            }
        }
    }
}

extension Job.Report.Row {
    public var waited: Job.Report.Waits? {
        if let opens { .date(opens) } else { waits.flatMap(Job.Report.Waits.init) }
    }

    public func report(measures: [Job.Measure] = []) -> Job.Report {
        Job.Report(
            job: job,
            number: number,
            by: by,
            at: at,
            outcome: outcome,
            summary: summary,
            body: body,
            measures: measures,
            waits: waited
        )
    }
}
