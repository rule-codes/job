public import Job
import Job_Pause
import Job_SQL
import Job_Schema
import Job_Store
import Time

extension Job.Laws {
    public static func J25<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        @Sendable func pause(_ target: String, until: Time.Instant? = nil, reason: String = "Moving house.") async throws(Job.Refusal) -> Job.Pause {
            try await f.write { c, m throws(Job.Refusal) in try Job.Write.pause("place", of: target, reason: reason, until: until, by: "owner", at: m, on: c) }
        }
        func live() async throws(Job.Refusal) -> [Job.Pause.Number] {
            try await f.read { c, m throws(ISO.`9075`.`3`.Error) in try Job.Pause.Row.all.live(at: m).order { $0.number }.select { $0.number }.fetch.all(c) }
        }
        let open = try await pause("harbour")
        let short = try await pause("quay", until: try f.after(seconds: 60))
        found.expect(try await live() == [open.number, short.number], "a pause does not stand from its moment on")
        let now = f.now
        found.expect(await f.refuses { () throws(Job.Refusal) in try await pause("quay", until: now) }, "a pause that ends when it starts is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await pause("quay", reason: " ") }, "a pause without a reason is kept")
        let job = try await f.job()
        let passages = try await f.write { c, m throws(Job.Refusal) in try Job.Write.pass([open.number, short.number], job: job.number, by: "one", why: "The boat sinks.", at: m, on: c) }
        let kept = try await f.read { c, _ throws(ISO.`9075`.`3`.Error) in try Job.Pause.Passage.Row.order { $0.pause }.fetch.all(c).map(\.passage) }
        found.expect(kept == passages && kept.count == 2, "who passed a pause, and why, does not read back")
        found.expect(
            await f.refuses { () throws(Job.Refusal) in try await f.write { c, m throws(Job.Refusal) in try Job.Write.pass([open.number], job: job.number, by: "one", why: "", at: m, on: c) } },
            "a pause is passed without a why"
        )
        try f.advance(minutes: 1)
        found.expect(!short.stands(at: f.now) && open.stands(at: f.now), "a pause's own reading of a moment is wrong")
        found.expect(try await live() == [open.number], "a pause stands past its end")
        let ended = try await f.write { c, m throws(Job.Refusal) in try Job.Write.resume(open.number, by: "owner", at: m, on: c) }
        found.expect(ended.until == f.now, "an ended pause does not give the moment it ended")
        found.expect(try await live().isEmpty, "an ended pause stands")
        let again = await f.refusal { () throws(Job.Refusal) in try await f.write { c, m throws(Job.Refusal) in try Job.Write.resume(open.number, by: "owner", at: m, on: c) } }
        found.expect(again == .notFound, "a pause that stands no more is ended again")
        let both = try await f.together({ () throws(Job.Refusal) in try await pause("pier") }, and: { () throws(Job.Refusal) in try await pause("mole") })
        found.expect(both.0.number != both.1.number, "two pauses set at once have one number")
    }
}
