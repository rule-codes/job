public import ISO_9075_3
public import Job
import Job_Follow
import Job_SQL
import SQL
import SQL_Macros
public import Time

extension Job.Read {
    public static func unknown(among jobs: [Job.Number], on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job.Number? {
        guard !jobs.isEmpty else { return nil }
        let known = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Row.where { $0.number.in(jobs) }.select { $0.number }.fetch.all(c) }
        return jobs.lazy.filter { !known.contains($0) }.min()
    }

    public static func circle(
        of number: Job.Number,
        following earlier: [Job.Number],
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> String? {
        guard !earlier.isEmpty else { return nil }
        let path = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> [Job.Number] in
            let reached = try Job.Follow.reached(from: earlier, at: m).fetch.all(c)
            guard reached.contains(number) else { return [] }
            let edges = try Job.Follow.where { $0.job.in(reached) }.standing(at: m).fetch.all(c)
            return Job.Follow.path(from: earlier.sorted(), to: number, over: Dictionary(grouping: edges, by: \.job).mapValues { $0.map(\.earlier).sorted() })
        }
        guard !path.isEmpty else { return nil }
        return "job \(number) would follow itself: it would follow \(path.map { "job \($0)" }.joined(separator: ", which follows "))"
    }

    public static func waits(of job: Job.Number, at m: Time.Instant, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> [Job.Number] {
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try Job.Follow.where { $0.job.eq(job) }.waiting(at: m).order { $0.earlier }.select { $0.earlier }.fetch.all(c)
        }
    }
}
