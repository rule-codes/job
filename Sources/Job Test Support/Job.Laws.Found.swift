public import Job

extension Job.Laws {
    public struct Found: Sendable {
        public private(set) var list: [String] = []

        public init() {}
    }
}

extension Job.Laws.Found {
    package mutating func expect(_ holds: Bool, _ violation: @autoclosure () -> String) {
        if !holds { list.append(violation()) }
    }
}
