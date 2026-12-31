public import Job
import Product_Macro

extension Job.Cause {
    @Memberwise
    public struct Made: Hashable, Sendable {
        public let number: Job.Number
        public let standing: Job.Standing
        public let isTaken: Bool
        public let text: String
        public let causes: [Job.Cause]
    }
}

extension Job.Cause.Made {
    public var isEnded: Bool { standing == .accepted || standing == .withdrawn }

    public var isRead: Bool { standing == .accepted || standing == .withdrawn && isTaken }
}
