extension Job.Question {
    public enum Settled: Hashable, Sendable {
        case excluded
        case included
    }
}
