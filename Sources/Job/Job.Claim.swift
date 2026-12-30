public import Cardinal
public import JSON
public import JSON_Macros
internal import JSON_Time
import Product_Macro
public import Time

extension Job {
    @Memberwise
    @Coded
    public struct Claim: JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let number: Number
        public let by: String
        public let claimed: Time.Instant
        public let until: Time.Instant
        @Default(nil) public let released: Time.Instant?
        @Default(nil) public let renewed: Time.Instant?
    }
}

extension Job.Claim {
    public static var minutes: Cardinal { Cardinal(90) }

    public static var longest: Cardinal { Cardinal(527_040) }

    public func holds(at moment: Time.Instant) -> Bool {
        claimed <= moment && moment < until && (released.map { $0 > moment } ?? true)
    }
}
