public import JSON
public import JSON_Macros

extension Job {
    @Coded
    public struct Measure: JSON.Coded, Hashable, Sendable {
        public let name: String
        public let value: Value

        public init(name: String, value: Value) {
            self.name = name
            self.value = value
        }
    }
}
