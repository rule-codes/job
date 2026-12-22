public import JSON
public import JSON_Macros
internal import JSON_Time
public import Time

extension Job {
    @Coded
    public struct Amendment: JSON.Coded, Hashable, Sendable {
        public let job: Job.Number
        public let number: Number
        public let by: String
        public let at: Time.Instant
        public let text: String
        public let replaced: String

        public init(job: Job.Number, number: Number, by: String, at: Time.Instant, text: String, replaced: String) {
            self.job = job
            self.number = number
            self.by = by
            self.at = at
            self.text = text
            self.replaced = replaced
        }
    }
}
