public import Cardinal
public import ISO_9075_3
public import Job
public import Job_Pause
import Job_SQL
import SQL
import SQL_Macros
public import Time

extension Job.Write {
    public static func halt(
        _ jobs: [Job.Number],
        by: String,
        why: String,
        minutes: Cardinal,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> [Job.Hold] {
        guard !by.isEmpty else { throw .unreadable("a hold names who set it") }
        guard !jobs.isEmpty else { throw .unreadable("a hold names the jobs it keeps from starting") }
        guard minutes >= .one, minutes <= Job.Claim.longest else { throw .unreadable("a hold runs from 1 to \(Job.Claim.longest) minutes") }
        guard !why.allSatisfy(\.isWhitespace) else { throw .unreadable("a hold says why") }
        let until: Time.Instant
        do throws(Time.Instant.Error) {
            until = try m + Time.Minute(Int128(Int(bitPattern: minutes)))
        } catch { throw .unreadable("a hold ends at a time the ledger can hold") }
        let jobs = Set(jobs).sorted()
        for job in jobs { _ = try hold(job: job, on: c) }
        let own = own(jobs, by: by, at: m)
        return try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try own.where { $0.why.neq(why) }.update { $0.until = #bind(m) }.execute(c)
            let renewed = try own.update { $0.until = #bind(until) }.returning(\.self).fetch.all(c).map(\.hold)
            let made = Set(jobs).subtracting(renewed.map(\.job)).sorted().map { Job.Hold(job: $0, by: by, why: why, from: m, until: until) }
            if !made.isEmpty {
                try Job.Hold.Row.insert(
                    values: { made.map(Job.Hold.Row.init) },
                    existing: { ($0.job, $0.by, $0.from) },
                    doUpdate: { row, new in
                        row.why = new.why
                        row.until = new.until
                    }
                ).execute(c)
            }
            return (renewed + made).sorted { ($0.job, $0.from) < ($1.job, $1.from) }
        }
    }

    public static func lift(_ jobs: [Job.Number], by: String, at m: Time.Instant, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> [Job.Hold] {
        let jobs = Set(jobs).sorted()
        for job in jobs { _ = try hold(job: job, on: c) }
        return try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try own(jobs, by: by, at: m).update { $0.until = #bind(m) }.returning(\.self).fetch.all(c).map(\.hold).sorted { ($0.job, $0.from) < ($1.job, $1.from) }
        }
    }

    private static func own(_ jobs: [Job.Number], by: String, at m: Time.Instant) -> SQL.Where<Job.Hold.Row> {
        Job.Hold.Row.where { $0.job.in(jobs) && $0.by.eq(by) }.live(at: m)
    }
}
