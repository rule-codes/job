public import Job
import Job_Follow
import Job_Schema
import Job_Store

extension Job.Laws {
    public static func J27<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        var jobs: [Job.Number] = []
        for text in ["A.", "B.", "C.", "D.", "E."] { jobs.append(try await f.job(text).number) }
        let (a, b, last, d, e) = (jobs[0], jobs[1], jobs[2], jobs[3], jobs[4])
        @Sendable func follow(_ job: Job.Number, _ earlier: [Job.Number], by: String = "one") async throws(Job.Refusal) -> Job.Follow.Declaration {
            try await f.write { c, m throws(Job.Refusal) in try Job.Write.follow(job, earlier: earlier, by: by, at: m, on: c) }
        }
        func waits(_ job: Job.Number) async throws(Job.Refusal) -> [Job.Number] {
            try await f.write { c, m throws(Job.Refusal) in try Job.Read.waits(of: job, at: m, on: c) }
        }
        _ = try await follow(b, [a])
        let second = try await follow(last, [b, a, a])
        found.expect(second.number == 1, "the first declaration of a job is not its number 1")
        found.expect(try await waits(last) == [a, b], "a job does not wait on each job it follows, once")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await follow(a, [a]) }, "a job follows itself")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await follow(a, [99]) }, "a job follows one the ledger does not hold")
        let circle = await f.refusal { () throws(Job.Refusal) in try await follow(a, [last]) }
        found.expect(
            circle == .unreadable("job \(a) would follow itself: it would follow job \(last), which follows job \(a)"),
            "a circle is kept, or its refusal does not say which jobs close it: \(String(describing: circle))"
        )
        try await f.report(a, .done)
        found.expect(try await waits(b) == [a], "a job that is reported done and not accepted lets the next one go")
        try await f.report(a, .accepted, by: "owner")
        found.expect(try await waits(b).isEmpty, "a job waits on an accepted one")
        try await f.report(b, .withdrawn, by: "owner")
        found.expect(try await waits(last).isEmpty, "a job waits on a withdrawn one")
        try f.advance(minutes: 1)
        let replaced = try await follow(last, [d])
        found.expect(replaced.number == 2, "a later declaration does not take the next number")
        found.expect(try await waits(last) == [d], "a later declaration does not replace the earlier one")
        try await f.claim(d, "one")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await follow(d, [], by: "two") }, "a job that another holds is declared")
        _ = try await f.ledger.release(job: d, by: "one")
        let crossed = await f.refuses { () throws(Job.Refusal) in
            try await f.together({ () throws(Job.Refusal) in try await follow(d, [e]) }, and: { () throws(Job.Refusal) in try await follow(e, [d]) })
        }
        found.expect(crossed, "two declarations made at once close a circle")
        let kept = try await waits(d).count + waits(e).count
        found.expect(kept == 1, "of two declarations that would close a circle, \(kept) are kept and not one")
    }
}
