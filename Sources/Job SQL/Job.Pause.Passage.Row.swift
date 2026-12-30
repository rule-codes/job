public import Job_Pause
public import SQL
import SQL_Macros
public import Time

extension Job.Pause.Passage {
    @Table("pausePassages")
    public struct Row: SQL.Table, Hashable, Sendable {
        public let pause: Job.Pause.Number
        public let job: Job.Number
        @Column("session") public let by: String
        public let why: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant

        public init(_ passage: Job.Pause.Passage) {
            pause = passage.pause
            job = passage.job
            by = passage.by
            why = passage.why
            at = passage.at
        }
    }
}

extension Job.Pause.Passage.Row {
    public var passage: Job.Pause.Passage { Job.Pause.Passage(pause: pause, job: job, by: by, why: why, at: at) }
}
