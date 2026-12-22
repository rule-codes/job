public import Coder
public import JSON
public import Time

extension Job.Report {
    public enum Waits: Hashable, Sendable {
        case job(Job.Number)
        case question(Job.Question.Number)
        case date(Time.Instant)
        case working(String)
    }
}

extension Job.Report.Waits: LosslessStringConvertible {
    public init?(_ description: String) {
        guard let space = description.firstIndex(of: " ") else { return nil }
        let kind = description[..<space]
        let value = description[description.index(after: space)...]
        guard !value.isEmpty else { return nil }
        switch kind {
        case "job":
            guard let number = Int(value) else { return nil }
            self = .job(Job.Number(number))

        case "question":
            guard let number = Int(value) else { return nil }
            self = .question(Job.Question.Number(number))

        case "date":
            guard let seconds = Int64(value) else { return nil }
            self = .date(.init(secondsSinceUnixEpoch: seconds))

        case "working": self = .working(String(value))
        default: return nil
        }
    }

    public var description: String {
        switch self {
        case .job(let number): "job \(number)"
        case .question(let number): "question \(number)"
        case .date(let moment): "date \(moment.seconds)"
        case .working(let line): "working \(line)"
        }
    }
}

extension Job.Report.Waits: JSON.Coded {
    public static var coder: Map<Swift.String, Job.Report.Waits, JSON.Error>.Coder<JSON.String> {
        Map.Coder(
            upstream: JSON.String(),
            forward: { (text: consuming Swift.String) throws(JSON.Error) in
                let text = copy text
                guard let waits = Job.Report.Waits(text) else { throw .typeMismatch(expected: "job, question, date or working and its value", got: text) }
                return waits
            },
            backward: { (waits: borrowing Job.Report.Waits) throws(JSON.Error) in waits.description }
        )
    }
}
