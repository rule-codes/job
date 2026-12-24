public import SQL
public import Time

extension Job {
    public enum Refusal: Swift.Error, Hashable, Sendable {
        case notFound
        case held(by: String, until: Time.Instant)
        case unreadable(String)
        case unavailable
    }
}

extension Job.Refusal: CustomStringConvertible {
    public var description: String {
        switch self {
        case .notFound: "not held by the ledger"
        case .held(let by, let until): "held by \(by) until \(until.seconds) (seconds since 1970)"
        case .unreadable(let reason): reason
        case .unavailable: "the ledger could not be read or written just now; try again"
        }
    }
}

extension Job.Refusal: SQL.Failure {
    public init(_ error: ISO.`9075`.`3`.Error) {
        self = .unavailable
    }
}
