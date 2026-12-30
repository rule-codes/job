import Cardinal
public import Job
import Job_Check
import Job_SQL
import Job_Schema
import Job_Store
import SQL
import SQL_Macros

extension Job.Laws {
    public static func J28<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let cause = Job.Cause(source: "The night watch", subject: "harbour", rule: "lamp", inputs: "tide 7")
        let first = try await f.job("Light it.").number
        @Sendable func attribute(_ job: Job.Number, _ causes: [Job.Cause]) async throws(Job.Refusal) -> Cardinal {
            try await f.write { c, _ throws(Job.Refusal) in try Job.Write.attribute(job, causes: causes, on: c) }
        }
        func rows(_ chosen: SQL.Where<Job.Cause.Row>) async throws(Job.Refusal) -> [Job.Number] {
            try await f.read { c, _ throws(ISO.`9075`.`3`.Error) in try chosen.order { $0.job }.select { $0.job }.fetch.all(c) }
        }
        let later = Job.Cause(source: "The night watch", subject: "harbour", rule: "lamp", inputs: "tide 8")
        found.expect(try await attribute(first, [cause, later]) == 1, "two causes of one subject and rule are kept for one job")
        found.expect(try await attribute(first, [later]) == 0, "a cause the job has is named again")
        let stored = try await f.read { c, _ throws(ISO.`9075`.`3`.Error) in try Job.Cause.Row.where { $0.job.eq(first) }.fetch.all(c) }
        found.expect(stored.map(\.cause) == [cause] && stored.first?.kind == "lamp", "a cause does not read back: \(stored)")
        let other = try await f.job("Another.").number
        _ = try await attribute(other, [Job.Cause(source: "The day watch", subject: "harbour", rule: "lamp")])
        let about = Job.Cause.Row.all.about(later)
        let now = f.now
        found.expect(try await rows(about.open(at: now)) == [first], "a job of a cause is not found while it is not ended, whatever the inputs")
        try await f.report(first, .done)
        found.expect(try await rows(about.open(at: now)) == [first], "a job that is done and not accepted leaves its cause free")
        found.expect(try await rows(about.judged(with: cause.inputs, at: now)).isEmpty, "a cause is judged before its job ended")
        try await f.report(first, .accepted, by: "owner")
        found.expect(try await rows(about.open(at: now)).isEmpty, "an accepted job keeps its cause")
        found.expect(try await rows(about.judged(with: cause.inputs, at: now)) == [first], "a cause is not judged by a job that ended on the same inputs")
        found.expect(try await rows(about.judged(with: later.inputs, at: now)).isEmpty, "a cause is judged by a job that ended on other inputs")
    }
}
