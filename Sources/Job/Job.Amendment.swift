public import Time

extension Job {
    public struct Amendment: Hashable, Sendable {
        public let job: Int
        public let number: Int
        public let by: String
        public let at: Time.Instant
        public let text: String
        public let replaced: String

        public init(job: Int, number: Int, by: String, at: Time.Instant, text: String, replaced: String) {
            self.job = job
            self.number = number
            self.by = by
            self.at = at
            self.text = text
            self.replaced = replaced
        }
    }
}
