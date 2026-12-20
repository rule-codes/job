public import Time

extension Job {
    public struct Wanted: Sendable, Hashable {
        public let text: String
        public let opens: Time.Instant?

        public init(_ text: String, opens: Time.Instant? = nil) {
            self.text = text
            self.opens = opens
        }
    }
}
