public import Cardinal
public import JSON
public import JSON_Macros
internal import JSON_Time
import Product_Macro
public import SQL
import SQL_Macros
public import Time

extension Job {
    @Memberwise
    @Table("ledgerClaims")
    @Coded
    public struct Claim: SQL.Table, JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let number: Number
        public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let claimed: Time.Instant
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let until: Time.Instant
        @Default(nil) @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let released: Time.Instant?
        @Default(nil) @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let renewed: Time.Instant?
    }
}

extension Job.Claim {
    public static var minutes: Cardinal { Cardinal(90) }

    public static var longest: Cardinal { Cardinal(527_040) }

    public func holds(at moment: Time.Instant) -> Bool {
        claimed <= moment && moment < until && (released.map { $0 > moment } ?? true)
    }
}
