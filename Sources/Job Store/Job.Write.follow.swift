public import ISO_9075_3
public import Job
public import Job_Follow
import Job_SQL
import SQL
import SQL_Macros
public import Time

extension Job.Write {
    public static func follow(
        _ number: Job.Number,
        earlier: [Job.Number],
        by: String,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Follow.Declaration {
        try hold(chain: number, following: earlier, at: m, on: c)
        try unheld(number, by: by, at: m, on: c)
        guard !earlier.contains(number) else { throw .unreadable("a job does not follow itself") }
        if let missing = try Job.Read.unknown(among: earlier, on: c) { throw .unreadable("job \(missing) is not held by the ledger") }
        if let circle = try Job.Read.circle(of: number, following: earlier, at: m, on: c) { throw .unreadable(circle) }
        return try declare(number, follows: earlier, by: by, at: m, on: c)
    }

    public static func hold(chain number: Job.Number, following earlier: [Job.Number], at m: Time.Instant, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal)
    {
        let reached = earlier.isEmpty ? [] : try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Follow.reached(from: earlier, at: m).fetch.all(c) }
        for job in Set(reached).union([number]).sorted() { _ = try hold(job: job, on: c) }
    }

    public static func declare(
        _ number: Job.Number,
        follows earlier: [Job.Number],
        by: String,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Follow.Declaration {
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            let latest = try next(Job.Follow.Declaration.where { $0.job.eq(number) }.select { $0.number.max() }, on: c)
            let declaration = Job.Follow.Declaration(job: number, number: latest, by: by, at: m)
            try Job.Follow.Declaration.insert { declaration }.execute(c)
            let follows = Set(earlier).sorted().map { Job.Follow(job: number, declaration: latest, earlier: $0) }
            if !follows.isEmpty { try Job.Follow.insert { follows }.execute(c) }
            return declaration
        }
    }
}
