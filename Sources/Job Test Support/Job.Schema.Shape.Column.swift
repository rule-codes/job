public import Job_Schema

extension Job.Schema.Shape {
    public struct Column: Equatable {
        public let name: String
        public let nullable: Bool
    }
}
