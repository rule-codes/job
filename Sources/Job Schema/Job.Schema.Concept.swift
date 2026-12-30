public import ISO_9075_2
public import Job

extension Job.Schema {
    public enum Concept: String, CaseIterable, Hashable, Sendable {
        case limits
        case pauses
        case holds
        case follows
        case causes
        case waves
    }
}

extension Job.Schema.Concept {
    public var statements: [ISO.`9075`.`2`.Fragment] {
        switch self {
        case .limits: [Job.Schema.limits]
        case .pauses: [Job.Schema.pauses, Job.Schema.passages]
        case .holds: [Job.Schema.holds]
        case .follows: [Job.Schema.declarations, Job.Schema.follows]
        case .causes: Job.Schema.causes + Job.Schema.kinds
        case .waves: [Job.Schema.waves]
        }
    }
}
