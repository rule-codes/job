public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
import Product_Macro
public import Time

extension Job.Pause {
    @Memberwise
    @Coded
    public struct Passage: JSON.Coded, Hashable, Sendable {
        public let pause: Job.Pause.Number
        public let job: Job.Number
        public let by: String
        public let why: String
        public let at: Time.Instant
    }
}
