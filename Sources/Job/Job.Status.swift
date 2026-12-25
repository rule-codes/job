public import JSON
public import JSON_Macros
import Product_Macro

extension Job {
    @Memberwise
    @Coded
    public struct Status: JSON.Coded, Hashable, Sendable {
        public let job: Job
        public let standing: Job.Standing
        public let holder: Job.Claim?
        public let latest: Job.Report?
        public let waits: [Job.Report.Waits]
    }
}
