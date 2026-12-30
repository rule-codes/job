public import Job

extension Job.Check {
    public struct Row: Hashable, Sendable {
        public let subject: Subject
        public let cause: Job.Cause
        public let text: String
        public let evidence: [String]
        public let again: String?

        public init(subject: Subject, cause: Job.Cause, text: String, evidence: [String] = [], again: String? = nil) {
            self.subject = subject
            self.cause = cause
            self.text = text
            self.evidence = evidence
            self.again = again
        }
    }
}

extension Job.Check.Row {
    public func names(_ job: Job.Cause.Made) -> Bool { job.causes.contains { $0.key == cause.key } }

    public func judged(in jobs: [Job.Cause.Made]) -> Bool {
        let read = read(in: jobs)
        return !read.isEmpty && unlisted(by: read).isEmpty
    }

    func read(in jobs: [Job.Cause.Made]) -> [Job.Cause.Made] { jobs.filter { $0.isRead && names($0) } }

    func unlisted(by jobs: [Job.Cause.Made]) -> [String] {
        let lines = Set(jobs.flatMap { $0.text.split(separator: "\n") })
        let listed = Set(lines.flatMap { line in [line] + line.indices.filter { line[$0...].hasPrefix(": ") }.map { line[..<$0] } })
        return evidence.filter { !listed.contains($0[...]) }
    }

    func text(after jobs: [Job.Cause.Made]) -> String {
        guard let again, let earlier = read(in: jobs).last else { return text }
        return "\(text)\n\nThis was held before, and job \(earlier.number) read why. \(again)"
    }
}
