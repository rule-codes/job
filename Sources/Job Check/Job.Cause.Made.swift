public import Job

extension Job.Cause {
    public struct Made: Hashable, Sendable {
        public let number: Job.Number
        public let standing: Job.Standing
        public let isTaken: Bool
        public let text: String
        public let causes: [Job.Cause]

        public init(number: Job.Number, standing: Job.Standing, isTaken: Bool, text: String, causes: [Job.Cause]) {
            self.number = number
            self.standing = standing
            self.isTaken = isTaken
            self.text = text
            self.causes = causes
        }
    }
}

extension Job.Cause.Made {
    public var isEnded: Bool { standing == .accepted || standing == .withdrawn }

    public var isRead: Bool { standing == .accepted || standing == .withdrawn && isTaken }
}
