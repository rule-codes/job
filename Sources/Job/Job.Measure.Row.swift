public import SQL
import SQL_Macros

extension Job.Measure {
    @Table("ledgerMeasures")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let job: Int
        public let report: Int
        public let name: String
        public let value: Int

        public init(job: Int, report: Int, name: String, value: Int) {
            self.job = job
            self.report = report
            self.name = name
            self.value = value
        }
    }
}

extension Job.Measure.Row {
    public var measure: Job.Measure { Job.Measure(name: name, value: value) }
}
