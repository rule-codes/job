public import Cardinal
public import ISO_9075_3
public import Job
public import Job_Limit
import Job_SQL
import SQL
import SQL_Macros
public import Time

extension Job.Write {
    public static func limit(
        _ resource: String,
        to value: Cardinal?,
        by: String,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Limit {
        guard line(resource) else { throw .unreadable("a limit names its resource in one line") }
        guard value.map({ $0 <= Cardinal(UInt(Int.max)) }) ?? true else { throw .unreadable("a limit is a number the ledger can hold, or none") }
        return try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            let limit = Job.Limit(resource: resource, value: value.map(Int.init(bitPattern:)), by: by, at: m)
            try Job.Limit.Row.insert { Job.Limit.Row(limit) }.execute(c)
            return limit
        }
    }
}
