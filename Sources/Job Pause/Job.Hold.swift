public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
import Product_Macro
public import Time

extension Job {
    @Memberwise
    @Coded
    public struct Hold: JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let by: String
        public let why: String
        public let from: Time.Instant
        public let until: Time.Instant
    }
}
