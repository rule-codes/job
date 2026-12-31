public import JSON
public import JSON_Macros
public import Job

extension Job.Wave {
    @Coded
    public struct Issue: JSON.Coded, Hashable, Sendable {
        public let tracker: String
        public let number: Number

        public init(tracker: String, number: Number) {
            self.tracker = tracker
            self.number = number
        }
    }
}
