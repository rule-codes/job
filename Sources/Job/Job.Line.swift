public import JSON
public import JSON_Macros
internal import JSON_Time
import Product_Macro
public import Time

extension Job {
    @Memberwise
    @Coded
    public struct Line: JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let holder: String?
        public let outcome: Job.Report.Outcome?
        public let summary: String?
        public let reported: Time.Instant?
    }
}

extension Job.Line {
    public var standing: Job.Standing { Job.Standing(latest: outcome, held: holder != nil) }
}
