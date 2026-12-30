import JSON
import JSON_Macros
import JSON_Time
import Time

extension Job.Refusal {
    @Coded
    struct Told: JSON.Coded, Hashable, Sendable {
        let refusal: String
        let by: String?
        let until: Time.Instant?
        let reason: String?
    }
}

extension Job.Refusal.Told {
    init(_ refusal: Job.Refusal) {
        switch refusal {
        case .notFound: self.init(refusal: "notFound", by: nil, until: nil, reason: nil)
        case .held(let by, let until): self.init(refusal: "held", by: by, until: until, reason: nil)
        case .unreadable(let reason): self.init(refusal: "unreadable", by: nil, until: nil, reason: reason)
        case .unavailable: self.init(refusal: "unavailable", by: nil, until: nil, reason: nil)
        }
    }

    func read() throws(JSON.Error) -> Job.Refusal {
        switch (refusal, by, until, reason) {
        case ("notFound", _, _, _): return .notFound
        case ("held", .some(let by), .some(let until), _): return .held(by: by, until: until)
        case ("unreadable", _, _, .some(let reason)): return .unreadable(reason)
        case ("unavailable", _, _, _): return .unavailable
        case (let other, _, _, _): throw .typeMismatch(expected: "a refusal of the ledger", got: other)
        }
    }
}
