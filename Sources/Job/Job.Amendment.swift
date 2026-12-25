public import JSON
public import JSON_Macros
internal import JSON_Time
import Product_Macro
public import Time

extension Job {
    @Memberwise
    @Coded
    public struct Amendment: JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let number: Number
        public let by: String
        public let at: Time.Instant
        public let text: String
        public let replaced: String
    }
}
