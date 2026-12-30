public import ISO_9075_3
public import Job
import Job_SQL
public import Job_Wave
import SQL
import SQL_Macros
public import Time

extension Job.Write {
    public static func open(_ issue: Job.Wave.Issue, title: String, at m: Time.Instant, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job.Wave {
        guard !title.allSatisfy(\.isWhitespace) else { throw .unreadable("a wave has a title") }
        for _ in 0..<attempts {
            let opened = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Job.Wave? in
                let wave = Job.Wave(number: try next(Job.Wave.Row.select { $0.number.max() }, on: c), issue: issue, title: title, opened: m)
                return try Job.Wave.Row.insert(values: { Job.Wave.Row(wave) }, existing: { $0.number }).changed(c) == 1 ? wave : nil
            }
            if let opened { return opened }
        }
        throw .unavailable
    }

    public static func hold(wave number: Job.Wave.Number, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job.Wave {
        let wave = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Wave.Row.where { $0.number.eq(number) }.held().fetch.one(c)?.wave }
        guard let wave else { throw .notFound }
        return wave
    }

    public static func close(_ number: Job.Wave.Number, at m: Time.Instant, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job.Wave {
        let wave = try hold(wave: number, on: c)
        guard wave.closed == nil else { return wave }
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Wave.Row.where { $0.number.eq(number) }.update { $0.closed = #bind(m) }.execute(c) }
        return Job.Wave(number: number, issue: wave.issue, title: wave.title, opened: wave.opened, closed: m)
    }
}
