public import Job

extension Job.Check {
    public struct Seen: Hashable, Sendable {
        public let subject: Subject
        public let evidence: [String]
    }
}
