public import Job
public import SQL
import SQL_Macros
public import Time

extension Job.Line {
    @Selection
    public struct Row: Hashable, Sendable {
        public let job: Job.Number
        public let holder: String?
        @Column(as: Job.Report.Outcome.RawRepresentation?.self) public let outcome: Job.Report.Outcome?
        public let summary: String?
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let reported: Time.Instant?
    }
}

extension Job.Line.Row {
    public var line: Job.Line { Job.Line(job: job, holder: holder, outcome: outcome, summary: summary, reported: reported) }

    public static func columns(of job: Job.Row.Definition, at m: Time.Instant) -> Columns {
        Columns(job: job.number, holder: job.holder(at: m), outcome: job.outcome(at: m), summary: job.summary(at: m), reported: job.reported(at: m))
    }
}
