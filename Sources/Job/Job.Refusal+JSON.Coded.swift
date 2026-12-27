public import JSON
internal import JSON_Time
public import Time

extension Job.Refusal {
    public struct Coder: JSON.Coding {
        let object = JSON.Object(
            JSON.Member("refusal", JSON.String()),
            JSON.Member("by", JSON.Optional(JSON.String()), absent: .some(nil)),
            JSON.Member("until", JSON.Optional(Time.Instant.coder), absent: .some(nil)),
            JSON.Member("reason", JSON.Optional(JSON.String()), absent: .some(nil))
        )

        public init() {}
    }
}

extension Job.Refusal.Coder {
    public var shape: JSON.Shape {
        Self.shape
    }

    private static let shape: JSON.Shape = Job.Refusal.Coder().object.shape

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Job.Refusal {
        let output = try object.parse(&input)
        switch (output.0, output.1, output.2, output.3) {
        case ("notFound", _, _, _): return .notFound
        case ("held", .some(let by), .some(let until), _): return .held(by: by, until: until)
        case ("unreadable", _, _, .some(let reason)): return .unreadable(reason)
        case ("unavailable", _, _, _): return .unavailable
        case (let other, _, _, _): throw .typeMismatch(expected: "a refusal of the ledger", got: other)
        }
    }

    public func serialize(_ output: borrowing Job.Refusal, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
        let members: (Swift.String, Swift.String?, Time.Instant?, Swift.String?) =
            switch copy output {
            case .notFound: ("notFound", nil, nil, nil)
            case .held(let by, let until): ("held", by, until, nil)
            case .unreadable(let reason): ("unreadable", nil, nil, reason)
            case .unavailable: ("unavailable", nil, nil, nil)
            }
        try object.serialize(members, into: &buffer)
    }
}

extension Job.Refusal: JSON.Coded {
    public static var coder: Coder { Coder() }
}
