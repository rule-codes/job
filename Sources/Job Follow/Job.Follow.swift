public import Job
import Job_SQL
import Product_Macro
public import SQL
import SQL_Macros
public import Time

extension Job {
    @Memberwise
    @Table("follows")
    public struct Follow: SQL.Table, Hashable, Sendable {
        public let job: Job.Number
        public let declaration: Declaration.Number
        public let earlier: Job.Number
    }
}

extension Job.Follow {
    public static func reached(from jobs: [Job.Number], at m: Time.Instant) -> some SQL.Statement<Job.Number> {
        SQL.With {
            Job.Row.where { $0.number.in(jobs) }.select { Reached.Columns(job: $0.number) }
                .union(
                    Reached.join(Self.all) { reached, follow in reached.job.eq(follow.job) }
                        .where { _, follow in Declaration.stands(follow.job, follow.declaration, at: m) }
                        .select { _, follow in Reached.Columns(job: follow.earlier) }
                )
        } query: {
            Reached.select { $0.job }
        }
    }

    public static func path(from follows: [Job.Number], to number: Job.Number, over later: [Job.Number: [Job.Number]]) -> [Job.Number] {
        var paths = follows.map { [$0] }
        var seen = Set(follows)
        var next = 0
        while next < paths.count {
            let path = paths[next]
            next += 1
            guard let last = path.last else { continue }
            if last == number { return path }
            for earlier in later[last] ?? [] where seen.insert(earlier).inserted { paths.append(path + [earlier]) }
        }
        return []
    }
}
