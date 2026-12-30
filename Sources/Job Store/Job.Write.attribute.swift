public import Cardinal
public import ISO_9075_3
public import Job
public import Job_Check
import Job_SQL
import SQL
import SQL_Macros

extension Job.Write {
    public static func attribute(
        _ job: Job.Number,
        causes: [Job.Cause],
        kind: (Job.Cause) -> String = \.rule,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Cardinal {
        _ = try hold(job: job, on: c)
        return try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            var known = Set(try Job.Cause.Row.where { $0.job.eq(job) }.fetch.all(c).map { [$0.subject, $0.rule] })
            let new = causes.filter { known.insert([$0.subject, $0.rule]).inserted }.map { Job.Cause.Row(job: job, cause: $0, kind: kind($0)) }
            if !new.isEmpty { try Job.Cause.Row.insert { new }.execute(c) }
            return Cardinal(UInt(new.count))
        }
    }
}
