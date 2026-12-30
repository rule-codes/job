public import JSON
public import JSON_Macros
internal import JSON_Time
public import Job
import Product_Macro
public import Time

extension Job {
    @Memberwise
    @Coded
    public struct Pause: JSON.Coded, Hashable, Sendable {
        public let number: Number
        public let reach: String
        public let target: String
        public let reason: String
        public let by: String
        public let at: Time.Instant
        public let until: Time.Instant?
    }
}

extension Job.Pause {
    public func stands(at moment: Time.Instant) -> Bool { at <= moment && until.map { moment < $0 } ?? true }
}
