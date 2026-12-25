public import JSON
public import JSON_Macros
internal import JSON_Time
import Product_Macro
public import Time

extension Job {
    @Memberwise
    @Coded
    public struct Report: JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let number: Number
        public let by: String
        public let at: Time.Instant
        public let outcome: Outcome
        public let summary: String
        @Default("") public let body: String
        @Default([]) public let measures: [Job.Measure]
        @Default(nil) public let waits: Waits?
    }
}
