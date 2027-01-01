public import JSON

extension Job.Refusal {
    public struct Coder: JSON.Coding {
        public init() {}
    }
}

extension Job.Refusal.Coder {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Job.Refusal
    public typealias Failure = JSON.Error

    public var shape: JSON.Shape { Self.shape }

    private static let shape: JSON.Shape = Job.Refusal.Told.coder.shape

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Job.Refusal {
        try Job.Refusal.Told.coder.parse(&input).read()
    }

    public func serialize(_ output: borrowing Job.Refusal, into buffer: inout Buffer) throws(JSON.Error) {
        try Job.Refusal.Told.coder.serialize(Job.Refusal.Told(copy output), into: &buffer)
    }
}

extension Job.Refusal: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension Job.Refusal.Coder: Swift.Sendable {}
extension Job.Refusal.Coder: Swift.Equatable {}
extension Job.Refusal.Coder: Swift.Hashable {}
