public import Job

extension Job {
    public struct Cause: Hashable, Sendable {
        public let source: String
        public let subject: String
        public let rule: String
        public let inputs: String

        public init(source: String, subject: String, rule: String = "", inputs: String = "") {
            self.source = source
            self.subject = subject
            self.rule = rule
            self.inputs = inputs
        }
    }
}

extension Job.Cause {
    public var key: Self { .init(source: source, subject: subject, rule: rule) }
}
