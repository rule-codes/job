public import JSON

extension Job {
    public enum Standing: String, CaseIterable, Hashable, Sendable {
        case open
        case held
        case done
        case blocked
        case accepted
        case withdrawn

        package init(latest: Job.Report.Outcome?, held: Bool) {
            self = latest?.standing ?? (held ? .held : .open)
        }
    }
}

extension Job.Standing: JSON.Coded {}
