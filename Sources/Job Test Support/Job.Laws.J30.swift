public import Job
import Job_SQL
import Job_Schema
import Job_Store
import Job_Wave
import SQL
import SQL_Macros

extension Job.Laws {
    public static func J30<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let issue = Job.Wave.Issue(tracker: "harbour", number: 7)
        @Sendable func open(_ title: String = "Paint the boats") async throws(Job.Refusal) -> Job.Wave {
            try await f.write { c, m throws(Job.Refusal) in try Job.Write.open(issue, title: title, at: m, on: c) }
        }
        @Sendable func close(_ number: Job.Wave.Number) async throws(Job.Refusal) -> Job.Wave {
            try await f.write { c, m throws(Job.Refusal) in try Job.Write.close(number, at: m, on: c) }
        }
        let wave = try await open()
        let kept = try await f.read { c, _ throws(ISO.`9075`.`3`.Error) in try Job.Wave.Row.where { $0.number.eq(wave.number) }.fetch.one(c)?.wave }
        found.expect(kept == wave && wave.issue == issue && wave.closed == nil, "a wave does not read back as it was opened")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await open(" ") }, "a wave without a title is opened")
        let both = try await f.together({ () throws(Job.Refusal) in try await open("One") }, and: { () throws(Job.Refusal) in try await open("Two") })
        found.expect(Set([wave.number, both.0.number, both.1.number]).count == 3, "two waves opened at once have one number")
        let closed = try await close(wave.number)
        found.expect(closed.closed == f.now, "a closed wave does not give the moment it closed")
        try f.advance(minutes: 1)
        found.expect(try await close(wave.number) == closed, "a wave closed again changes its moment")
        let held = try await f.write { c, _ throws(Job.Refusal) in try Job.Write.hold(wave: wave.number, on: c) }
        found.expect(held == closed, "a wave that is held does not say that it is closed")
        found.expect(await f.refusal { () throws(Job.Refusal) in try await close(99) } == .notFound, "a wave the ledger does not hold is closed")
    }
}
