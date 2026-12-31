import Cardinal
public import Job
import Job_Pause
import Job_SQL
import Job_Schema
import Job_Store

extension Job.Laws {
    public static func J26<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let first = try await f.job("One.").number
        let second = try await f.job("Two.").number
        @Sendable func halt(_ jobs: [Job.Number], by: String = "one", why: String = "The parts are late.", minutes: Cardinal = 60) async throws(Job.Refusal) -> [Job.Hold] {
            try await f.write { c, m throws(Job.Refusal) in try Job.Write.halt(jobs, by: by, why: why, minutes: minutes, at: m, on: c) }
        }
        func live() async throws(Job.Refusal) -> [Job.Hold] {
            try await f.read { c, m throws(ISO.`9075`.`3`.Error) in try Job.Hold.Row.all.live(at: m).order { ($0.job, $0.by, $0.from) }.fetch.all(c).map(\.hold) }
        }
        let made = try await halt([second, first, first])
        found.expect(made.map(\.job) == [first, second], "a hold does not name each of its jobs once, in order: \(made)")
        found.expect(try await live() == made, "a hold does not read back")
        _ = try await halt([first], by: "two", why: "I need it first.")
        try f.advance(minutes: 10)
        let renewed = try await halt([first])
        let hour = try f.after(seconds: 3600)
        found.expect(renewed.count == 1 && renewed.first?.from == made.first?.from && renewed.first?.until == hour, "the same hold again does not renew it")
        let changed = try await halt([first], why: "The parts are wrong.")
        found.expect(changed.first?.from == f.now, "a hold with another why does not start anew")
        let standing = try await live().filter { $0.job == first && $0.by == "one" }
        found.expect(standing == changed, "a hold with another why leaves the earlier one standing")
        let lifted = try await f.write { c, m throws(Job.Refusal) in try Job.Write.lift([first, second], by: "two", at: m, on: c) }
        found.expect(lifted.map(\.job) == [first] && lifted.first?.by == "two", "who lifts holds ends another's, or is told of one that was not there")
        let left = try await live()
        found.expect(!left.contains { $0.by == "two" }, "a lifted hold stands")
        _ = try await halt([second])
        let both = try await f.write { c, m throws(Job.Refusal) in try Job.Write.lift([second, first], by: "one", at: m, on: c) }
        found.expect(both.map(\.job) == [first, second], "what a holder lifts is not told in the order of its jobs: \(both)")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await halt([first], minutes: 0) }, "a hold of no time is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await halt([first], minutes: 527_041) }, "a hold longer than the longest is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await halt([]) }, "a hold of no job is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await halt([first], why: " ") }, "a hold without a why is kept")
        found.expect(await f.refusal { () throws(Job.Refusal) in try await halt([first, 99]) } == .notFound, "a job the ledger does not hold is held")
        try f.advance(minutes: 61)
        found.expect(try await live().isEmpty, "a hold stands past its end")
    }
}
