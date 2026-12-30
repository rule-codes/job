public import JSON
public import JSON_Macros
public import Job
public import SQL
import SQL_Macros

extension Job.Wave {
    @Selection
    @Coded
    public struct Issue: SQL.Table, JSON.Coded, Hashable, Sendable {
        @Column("repository") public let tracker: String
        @Column("issue") public let number: Int

        public init(tracker: String, number: Int) {
            self.tracker = tracker
            self.number = number
        }
    }
}
