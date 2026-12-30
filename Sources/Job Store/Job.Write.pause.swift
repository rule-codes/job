public import ISO_9075_3
public import Job
public import Job_Pause
import Job_SQL
import SQL
import SQL_Macros
public import Time

extension Job.Write {
    public static func pause(
        _ reach: String,
        of target: String,
        reason: String,
        until: Time.Instant?,
        by: String,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Pause {
        guard line(reach) else { throw .unreadable("a pause names its reach in one line") }
        guard !reason.allSatisfy(\.isWhitespace), !by.allSatisfy(\.isWhitespace) else { throw .unreadable("a pause says why and who set it") }
        guard until.map({ $0 > m }) ?? true else { throw .unreadable("the end of a pause lies after its start") }
        for _ in 0..<attempts {
            let added = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Job.Pause? in
                let number = try next(Job.Pause.Row.select { $0.number.max() }, on: c)
                let pause = Job.Pause(number: number, reach: reach, target: target, reason: reason, by: by, at: m, until: until)
                return try Job.Pause.Row.insert(values: { Job.Pause.Row(pause) }, existing: { $0.number }).changed(c) == 1 ? pause : nil
            }
            if let added { return added }
        }
        throw .unavailable
    }

    public static func resume(_ number: Job.Pause.Number, by: String, at m: Time.Instant, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job.Pause {
        guard !by.allSatisfy(\.isWhitespace) else { throw .unreadable("a pause is ended by someone") }
        let ended = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try Job.Pause.Row.where { $0.number.eq(number) }.live(at: m).update { $0.until = #bind(m) }.returning(\.self).fetch.one(c)?.pause
        }
        guard let ended else { throw .notFound }
        return ended
    }

    public static func pass(
        _ pauses: [Job.Pause.Number],
        job: Job.Number,
        by: String,
        why: String,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> [Job.Pause.Passage] {
        guard !by.isEmpty, !why.allSatisfy(\.isWhitespace) else { throw .unreadable("who passes a pause says who they are and why") }
        let passages = pauses.map { Job.Pause.Passage(pause: $0, job: job, by: by, why: why, at: m) }
        if !passages.isEmpty { try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Pause.Passage.Row.insert { passages.map(Job.Pause.Passage.Row.init) }.execute(c) } }
        return passages
    }
}
