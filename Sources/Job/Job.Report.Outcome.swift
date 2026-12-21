public import JSON

extension Job.Report {
    public enum Outcome: String, CaseIterable, Hashable, Sendable {
        case done
        case partial
        case blocked
        case accepted
        case withdrawn
        case reopened
        case opened
    }
}

extension Job.Report.Outcome {
    public var ends: Bool { self != .partial }

    public var standing: Job.Standing? {
        switch self {
        case .done: .done
        case .blocked: .blocked
        case .accepted: .accepted
        case .withdrawn: .withdrawn
        case .partial, .reopened, .opened: nil
        }
    }
}

extension Job.Report.Outcome: JSON.Coded {}
