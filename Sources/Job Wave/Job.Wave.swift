public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
import Product_Macro
public import Time

extension Job {
    @Memberwise
    @Coded
    public struct Wave: JSON.Coded, Hashable, Sendable {
        public let number: Number
        public let issue: Issue
        public let title: String
        public let opened: Time.Instant
        @Default(nil) public let closed: Time.Instant?
    }
}
