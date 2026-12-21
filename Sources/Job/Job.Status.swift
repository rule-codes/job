public import JSON
public import JSON_Macros

extension Job {
    @Coded
    public struct Status: JSON.Coded, Hashable, Sendable {
        public let job: Job
        public let standing: Job.Standing
        public let holder: Job.Claim?
        public let latest: Job.Report?
        public let waits: [Job.Report.Waits]

        public init(job: Job, standing: Job.Standing, holder: Job.Claim?, latest: Job.Report?, waits: [Job.Report.Waits]) {
            self.job = job
            self.standing = standing
            self.holder = holder
            self.latest = latest
            self.waits = waits
        }
    }
}
