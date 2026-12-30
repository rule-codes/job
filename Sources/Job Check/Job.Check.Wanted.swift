public import Job

extension Job.Check {
    public struct Wanted: Hashable, Sendable {
        public let subject: Subject
        public let text: String
    }
}
