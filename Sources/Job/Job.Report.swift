public import JSON
public import JSON_Macros
internal import JSON_Time
public import Time

extension Job {
    @Coded
    public struct Report: JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let number: Number
        public let by: String
        public let at: Time.Instant
        public let outcome: Outcome
        public let summary: String
        public let body: String
        public let measures: [Job.Measure]
        public let waits: Waits?

        public init(
            job: Job.Number,
            number: Number,
            by: String,
            at: Time.Instant,
            outcome: Outcome,
            summary: String,
            body: String = "",
            measures: [Job.Measure] = [],
            waits: Waits? = nil
        ) {
            self.job = job
            self.number = number
            self.by = by
            self.at = at
            self.outcome = outcome
            self.summary = summary
            self.body = body
            self.measures = measures
            self.waits = waits
        }
    }
}
