public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
import Product_Macro
public import Time

extension Job {
    @Memberwise
    @Coded
    public struct Limit: JSON.Coded, Hashable, Sendable {
        public let resource: String
        public let value: Int?
        public let by: String
        public let at: Time.Instant
    }
}
