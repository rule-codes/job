import Job
import Job_Check
import Job_Follow
import Job_Limit
import Job_Pause
import Job_SQL
public import Job_Schema
import Job_Wave
import SQL

extension Job.Schema.Shape {
    public static var declared: [Self] {
        sorted([
            shape(of: Job.Row.self),
            shape(of: Job.Amendment.Row.self),
            shape(of: Job.Claim.Row.self),
            shape(of: Job.Report.Row.self),
            shape(of: Job.Measure.Row.self),
            shape(of: Job.Question.Row.self),
            shape(of: Job.Question.Waiting.self),
            shape(of: Job.Question.Answer.Row.self),
            shape(of: Job.Question.Ending.self),
        ])
    }

    public static var concepts: [Self] {
        let limits = shape(of: Job.Limit.Row.self)
        return [
            Self(name: limits.name, columns: limits.columns + [Column(name: "bound", nullable: true)]),
            shape(of: Job.Pause.Row.self),
            shape(of: Job.Pause.Passage.Row.self),
            shape(of: Job.Hold.Row.self),
            shape(of: Job.Follow.Declaration.self),
            shape(of: Job.Follow.self),
            shape(of: Job.Cause.Row.self),
            shape(of: Job.Wave.Row.self),
        ]
    }

    private static func shape<Record: SQL.Table>(of record: Record.Type) -> Self {
        Self(
            name: Record.primary.name,
            columns: Record.Definition.all.map { column in
                Column(name: column.name, nullable: column.keyPath.map { type(of: $0).valueType is any Wrapping.Type } ?? true)
            }
        )
    }
}
