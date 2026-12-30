public import Job
import Job_Check
import Job_Schema
import Job_Store

extension Job.Laws {
    public static func J29<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        typealias Check = Job.Check<String>
        let cause = Job.Cause(source: "watch", subject: "harbour", rule: "lamp")
        let row = Check.Row(subject: "harbour", cause: cause, text: "Light it.\nOut: 7", evidence: ["Out: 7"], again: "Find out why.")
        func made(_ standing: Job.Standing, isTaken: Bool, _ text: String) -> Job.Cause.Made {
            .init(number: 1, standing: standing, isTaken: isTaken, text: text, causes: [cause])
        }
        func plan(_ jobs: [Job.Cause.Made], _ rows: [Check.Row] = [row], isComplete: Bool = true) -> Check.Plan { Check(rows: rows, isComplete: isComplete).plan(jobs) }
        let nothing = plan([], [])
        found.expect(plan([]).add.map(\.text) == [row.text], "a red row without a job makes none")
        found.expect(plan([made(.open, isTaken: false, row.text)]) == nothing, "a red row makes a second job, or changes one that says the same")
        let stale = plan([made(.open, isTaken: false, "Light it.\nOut: 6")])
        found.expect(stale.amend[1]?.text == row.text && stale.add.isEmpty, "a job that nobody took is not given the newest text")
        let taken = plan([made(.held, isTaken: true, "Light it.\nOut: 6")])
        found.expect(taken.seen[1]?.evidence == ["Out: 7"] && taken.amend.isEmpty && taken.add.isEmpty, "a job that was taken is not told only what is new")
        found.expect(plan([made(.done, isTaken: true, row.text)]) == nothing, "a job that is done and not accepted lets its cause make a second one")
        found.expect(plan([made(.accepted, isTaken: true, "Read.\nOut: 7: by hand")]).add.isEmpty, "what an accepted job read makes a job again")
        let again = plan([made(.accepted, isTaken: true, "Read.\nOut: 6")])
        found.expect(again.add.map(\.text) == ["\(row.text)\n\nThis was held before, and job 1 read why. Find out why."], "a job made again does not say which job read it before")
        found.expect(plan([made(.withdrawn, isTaken: false, row.text)]).add.map(\.text) == [row.text], "a job withdrawn before anyone took it counts as read")
        found.expect(plan([made(.open, isTaken: false, row.text)], []).withdraw == [1], "a job whose row is over is not withdrawn")
        found.expect(plan([made(.held, isTaken: true, row.text)], []).withdraw.isEmpty, "a job that was taken is withdrawn")
        found.expect(plan([made(.open, isTaken: false, row.text)], [], isComplete: false).withdraw.isEmpty, "a list that is not complete withdraws a job")
    }
}
