public import JSON
public import JSON_Macros
internal import JSON_Time
public import Time

extension Job {
    @Coded
    public struct Question: JSON.Coded, Hashable, Sendable {
        public let number: Number
        public let subject: String
        public let by: String
        public let asked: Time.Instant
        public let text: String
        public let jobs: [Job.Number]
        public let answer: Answer?
        public let ended: Time.Instant?

        public init(
            number: Number,
            subject: String,
            by: String,
            asked: Time.Instant,
            text: String,
            jobs: [Job.Number] = [],
            answer: Answer? = nil,
            ended: Time.Instant? = nil
        ) {
            self.number = number
            self.subject = subject
            self.by = by
            self.asked = asked
            self.text = text
            self.jobs = Set(jobs).sorted()
            self.answer = answer
            self.ended = ended
        }
    }
}

extension Job.Question {
    public var open: Bool { answer == nil && ended == nil }
}
