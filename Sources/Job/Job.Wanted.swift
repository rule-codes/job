public import JSON
public import JSON_Macros
internal import JSON_Time
public import Time

extension Job {
    @Coded
    public struct Wanted: JSON.Coded, Sendable, Hashable {
        public let text: String
        public let opens: Time.Instant?

        public init(_ text: String, opens: Time.Instant? = nil) {
            self.text = text
            self.opens = opens
        }
    }
}
