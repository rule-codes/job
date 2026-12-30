public import JSON
public import JSON_Macros
internal import JSON_Time
public import Time

@Coded
public struct Job: JSON.Coded, Hashable, Sendable {
    public let number: Number
    public let text: String
    public let added: Time.Instant?
    public let opens: Time.Instant?

    public init(number: Number, text: String, added: Time.Instant?, opens: Time.Instant? = nil) {
        self.number = number
        self.text = text
        self.added = added
        self.opens = opens
    }
}

extension Job {
    public func with(text: String) -> Job {
        Job(number: number, text: text, added: added, opens: opens)
    }
}
