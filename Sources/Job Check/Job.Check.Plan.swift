public import Job

extension Job.Check {
    public struct Plan: Hashable, Sendable {
        public internal(set) var add: [Wanted] = []
        public internal(set) var amend: [Job.Number: Wanted] = [:]
        public internal(set) var seen: [Job.Number: Seen] = [:]
        public internal(set) var withdraw: [Job.Number] = []
    }
}
