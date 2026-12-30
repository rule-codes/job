public import Job
public import SQL
import SQL_Macros

extension Job.Measure {
    @Table("ledgerMeasures")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let job: Job.Number
        public let report: Job.Report.Number
        public let name: String
        public let value: Job.Measure.Value

        public init(job: Job.Number, report: Job.Report.Number, name: String, value: Job.Measure.Value) {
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
