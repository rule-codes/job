public import JSON
public import JSON_Macros
internal import JSON_Time
public import SQL
import SQL_Macros
public import Time

@Table("ledgerJobs")
@Coded
public struct Job: SQL.Table, JSON.Coded, Hashable, Sendable {
    public let number: Number
    public let text: String
    @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let added: Time.Instant?
    @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?.self) public let opens: Time.Instant?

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
