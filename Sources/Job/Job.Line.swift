public import JSON
public import JSON_Macros
internal import JSON_Time
public import SQL
import SQL_Macros
public import Time

extension Job {
    @Selection
    @Coded
    public struct Line: JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let holder: String?
        @Column(as: Job.Report.Outcome.RawRepresentation?.self) public let outcome: Job.Report.Outcome?
        public let summary: String?
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let reported: Time.Instant?

        public init(job: Job.Number, holder: String?, outcome: Job.Report.Outcome?, summary: String?, reported: Time.Instant?) {
            self.job = job
            self.holder = holder
            self.outcome = outcome
            self.summary = summary
            self.reported = reported
        }
    }
}

extension Job.Line {
    public var standing: Job.Standing { Job.Standing(latest: outcome, held: holder != nil) }

    public static func columns(of job: Job.Definition, at m: Time.Instant) -> Columns {
        Columns(job: job.number, holder: job.holder(at: m), outcome: job.outcome(at: m), summary: job.summary(at: m), reported: job.reported(at: m))
    }
}
