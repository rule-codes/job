public import Coder
public import JSON
public import Time

extension Job.Report {
    public enum Waits: Hashable, Sendable {
        case job(Int)
        case question(Int)
        case date(Time.Instant)
        case working(String)
    }
}

extension Job.Report.Waits: LosslessStringConvertible {
    public init?(_ description: String) {
        let parts = description.split(separator: " ", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return nil }
        switch parts[0] {
        case "job":
            guard let number = Int(parts[1]) else { return nil }
            self = .job(number)

        case "question":
            guard let number = Int(parts[1]) else { return nil }
            self = .question(number)

        case "date":
            guard let seconds = Int64(parts[1]) else { return nil }
            self = .date(.init(secondsSinceUnixEpoch: seconds))

        case "working": self = .working(parts[1])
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
