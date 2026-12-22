import ISO_9075_Call_Level_Interface
public import Job
import Job_Store
import SQL
import Time

extension Job.Laws {
    public static func J1<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let missing: [(String, Job.Refusal?)] = [
            ("a job", await f.refusal { () throws(Job.Refusal) in try await f.status(99) }),
            ("a claim of a job", await f.refusal { () throws(Job.Refusal) in try await f.claim(99) }),
            ("a release of a job", await f.refusal { () throws(Job.Refusal) in try await f.ledger.release(job: 99, by: "one") }),
            ("a release of a claim", await f.refusal { () throws(Job.Refusal) in try await f.ledger.release(job: job.number, by: "one") }),
            ("a report of a job", await f.refusal { () throws(Job.Refusal) in try await f.report(99, .done) }),
            ("an amendment of a job", await f.refusal { () throws(Job.Refusal) in try await f.ledger.amend(job: 99, by: "one", text: "Other.") }),
            ("the amendments of a job", await f.refusal { () throws(Job.Refusal) in try await f.amendments(99) }),
            ("the claims of a job", await f.refusal { () throws(Job.Refusal) in try await f.claims(99) }),
            ("the reports of a job", await f.refusal { () throws(Job.Refusal) in try await f.reports(99) }),
            ("a question on a job", await f.refusal { () throws(Job.Refusal) in try await f.ask([job.number, 99]) }),
            ("a question", await f.refusal { () throws(Job.Refusal) in try await f.ledger.question(number: 99) }),
            ("an answer", await f.refusal { () throws(Job.Refusal) in try await f.ledger.answer(question: 99, by: "owner", text: "Yes.", approved: true) }),
            ("an ending", await f.refusal { () throws(Job.Refusal) in try await f.ledger.end(question: 99, by: "owner") }),
            ("a naming", await f.refusal { () throws(Job.Refusal) in try await f.ledger.name(question: 99, jobs: [job.number]) }),
        ]
        for (what, refusal) in missing {
            found.expect(refusal == .notFound, "\(what) that the ledger does not hold is not refused as not found: \(String(describing: refusal))")
        }
        found.expect(try await f.ledger.questions(open: false, after: nil, limit: 10).rows.isEmpty, "a question that was refused is kept")
    }

    public static func J2<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        async let first = f.result { () throws(Job.Refusal) in try await f.ledger.add(jobs: [Job.Wanted("One.")]) }
        async let second = f.result { () throws(Job.Refusal) in try await f.ledger.add(jobs: [Job.Wanted("Two."), Job.Wanted("Three.")]) }
        let (added, more) = await (first, second)
        let together = try (added.get() + more.get()).map(\.number)
        found.expect(together.sorted() == [1, 2, 3], "jobs added at the same moment on an empty ledger do not each get a number of their own: \(together)")
        let later = try await f.ledger.add(jobs: [Job.Wanted("Four."), Job.Wanted("Five.")]).map(\.number)
        let last = try await f.job("Six.").number
        found.expect(later == [4, 5] && last == 6, "jobs are not numbered in the order they are added: \(later), \(last)")
        async let a = f.result { () throws(Job.Refusal) in try await f.ask([1]) }
        async let b = f.result { () throws(Job.Refusal) in try await f.ask([2], text: "Why?") }
        let asked = try await [a, b].map { result throws(Job.Refusal) in try result.get().number }
        found.expect(asked.sorted() == [1, 2], "questions asked at the same moment do not each get a number of their own: \(asked)")
        found.expect(try await f.ask().number == 3, "questions are not numbered in the order they are asked")
        async let one = f.result { () throws(Job.Refusal) in try await f.report(1, .partial, summary: "First.", waits: .working("on")) }
        async let two = f.result { () throws(Job.Refusal) in try await f.report(1, .partial, by: "two", summary: "Second.", waits: .working("on")) }
        let numbers = try await [one, two].map { result throws(Job.Refusal) in try result.get().number }
        found.expect(numbers.sorted() == [1, 2], "reports written at the same moment do not each get a number of their own: \(numbers)")
        found.expect(try await f.reports(1).count == 2, "a report written at the same moment as another is lost")
        found.expect(try await f.rows(of: Job.self) == 6, "a job added at the same moment as another is lost")
    }

    public static func J3<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.add(jobs: [Job.Wanted("Kept."), Job.Wanted("")]) }, "an adding with an empty text is kept")
        found.expect(try await f.rows(of: Job.self) == 0, "a refused adding keeps a job")
        let job = try await f.job()
        let moment = f.now
        let refused = await f.refusal { () throws(Job.Refusal) in
            try await f.database.write(lifting: Job.Refusal.self) { c throws(Job.Refusal) in
                _ = try Job.Write.add([Job.Wanted("Added inside.")], at: moment, on: c)
                _ = try Job.Write.claim(job.number, by: "one", minutes: nil, at: moment, on: c)
                _ = try Job.Write.amend(job.number, by: "one", text: "Changed inside.", at: moment, on: c)
                _ = try Job.Write.report(job.number, by: "one", outcome: .partial, summary: "Inside.", body: "", measures: [.init(name: "files", value: 1)], waits: .working("on"), at: moment, on: c)
                let question = try Job.Write.ask("question", by: "one", text: "Inside?", jobs: [job.number], at: moment, on: c)
                _ = try Job.Write.answer(question.number, by: "owner", text: "Yes.", verdict: .accepted, at: moment, on: c)
                throw Job.Refusal.unreadable("the caller refuses after the writes")
            }
        }
        found.expect(refused == .unreadable("the caller refuses after the writes"), "the caller's refusal does not come back: \(String(describing: refused))")
        let tables = [
            try await f.rows(of: Job.self), try await f.rows(of: Job.Claim.self), try await f.rows(of: Job.Amendment.Row.self),
            try await f.rows(of: Job.Report.Row.self), try await f.rows(of: Job.Measure.Row.self), try await f.rows(of: Job.Question.Row.self),
            try await f.rows(of: Job.Question.Waiting.self), try await f.rows(of: Job.Question.Answer.self),
        ]
        found.expect(tables == [1, 0, 0, 0, 0, 0, 0, 0], "a write refused after it wrote keeps rows: \(tables)")
        found.expect(try await f.status(job.number).job.text == "Do the work.", "a write refused after it wrote keeps its text")
    }

    public static func J4<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        found.expect(job.added == f.now && job.text == "Do the work.", "a job does not say when it was added and what it says")
        let read = try await f.status(job.number).job
        found.expect(read == job, "a job reads back otherwise than it was added: \(read)")
        for texts in [[], [""], [" \n"]] as [[String]] {
            found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.add(jobs: texts.map { Job.Wanted($0) }) }, "a job without a text is kept: \(texts)")
        }
    }

    public static func J5<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let opens = f.now + .seconds(3600)
        let later = try await f.job(opens: opens)
        let now = try await f.job("Now.")
        found.expect(later.opens == opens, "a job does not keep the time it opens")
        found.expect(try await f.status(later.number).waits == [.date(opens)], "a job added with a time does not wait on it")
        found.expect(try await f.status(now.number).waits.isEmpty, "a job added with no time waits")
        f.advance(minutes: 60)
        found.expect(try await f.status(later.number).waits.isEmpty, "a job does not open by itself at its time")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.job(opens: f.now) }, "a time that does not lie after the adding is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.job(opens: f.now - .seconds(60)) }, "a time before the adding is kept")
        let soon = f.now + .seconds(600)
        let late = f.now + .seconds(7200)
        let pair = try await f.ledger.add(jobs: [Job.Wanted("Soon.", opens: soon), Job.Wanted("Late.", opens: late)])
        found.expect(pair.map(\.opens) == [soon, late], "jobs added in one adding do not each keep their own time: \(pair.map(\.opens))")
        let read = (try await f.status(pair[0].number).waits, try await f.status(pair[1].number).waits)
        found.expect(read.0 == [.date(soon)] && read.1 == [.date(late)], "jobs added in one adding do not each wait on their own time")
        f.advance(minutes: 10)
        let opened = (try await f.status(pair[0].number).waits, try await f.status(pair[1].number).waits)
        found.expect(opened.0.isEmpty && opened.1 == [.date(late)], "a job added with another opens at the other's time")
        found.expect(
            await f.refuses { () throws(Job.Refusal) in try await f.ledger.add(jobs: [Job.Wanted("Kept."), Job.Wanted("Past.", opens: f.now)]) },
            "an adding in which one time does not lie after it is kept"
        )
    }

    public static func J6<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let plain = try await f.job("Plain.")
        let first = try await f.ledger.amend(job: job.number, by: "one", text: "Two.")
        f.advance(minutes: 1)
        let second = try await f.ledger.amend(job: job.number, by: "two", text: "Three.")
        found.expect(first.number == 1 && second.number == 2, "amendments are not numbered within their job")
        found.expect(first.replaced == "Do the work." && second.replaced == "Two.", "an amendment does not name the text it replaced")
        found.expect(try await f.status(job.number).job.text == "Three.", "a job does not have its latest text")
        let kept = try await f.amendments(job.number)
        found.expect(kept == [first, second], "a job does not keep its amendments oldest first, with who, when and what they replaced: \(kept)")
        let paged = try await f.ledger.amendments(job: job.number, after: 1, limit: 1)
        found.expect(paged.rows == [second] && !paged.more, "a page of amendments does not start after the one it names: \(paged.rows)")
        found.expect(try await f.amendments(plain.number).isEmpty, "a job that was not amended has amendments")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.amend(job: job.number, by: "one", text: "") }, "an amendment without a text is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.amend(job: job.number, by: "one", text: "Three.") }, "an amendment with the job's text is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.amend(job: job.number, by: "", text: "Four.") }, "an amendment by nobody is kept")
    }

    public static func J7<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let claim = try await f.claim(job.number, "one")
        let refusal = await f.refusal { () throws(Job.Refusal) in try await f.ledger.amend(job: job.number, by: "two", text: "Other.") }
        found.expect(refusal == .held(by: "one", until: claim.until), "an amendment of a job another holds is not refused with its holder: \(String(describing: refusal))")
        _ = try await f.ledger.amend(job: job.number, by: "one", text: "Mine.")
        found.expect(try await f.status(job.number).holder == claim, "an amendment ends the claim")
        for outcome in [Job.Report.Outcome.done, .accepted, .withdrawn, .blocked] {
            let settled = try await f.job("Settled \(outcome).")
            try await f.report(settled.number, outcome)
            found.expect(!(await f.refuses { () throws(Job.Refusal) in try await f.ledger.amend(job: settled.number, by: "two", text: "Again.") }), "a job that stands \(outcome) cannot be amended")
        }
    }

    public static func J8<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        try await f.report(job.number, .withdrawn, summary: "Not wanted.")
        let status = try await f.status(job.number)
        found.expect(status.standing == .withdrawn, "a job whose latest report says withdrawn is not withdrawn")
        found.expect(status.job.text == "Do the work." && status.latest?.outcome == .withdrawn, "a withdrawn job is not readable by its number")
    }

    public static func J9<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        found.expect(try await f.status(job.number).standing == .open, "a job nobody took is not open")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.claim(job.number, minutes: 0) }, "a claim of 0 minutes is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.claim(job.number, minutes: 527_041) }, "a claim of more than 366 days is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.claim(job.number, "") }, "a claim by nobody is kept")
        let claim = try await f.claim(job.number)
        found.expect(claim.until == f.now + .seconds(5400) && claim.claimed == f.now, "a claim with no length does not run 90 minutes from now")
        let status = try await f.status(job.number)
        found.expect(status.standing == .held && status.holder?.by == "one", "a claimed job is not held by its claimer")
        let short = try await f.claim(try await f.job("Short.").number, minutes: 1)
        let long = try await f.claim(try await f.job("Long.").number, minutes: 527_040)
        found.expect(short.until == f.now + .seconds(60) && long.until == f.now + .seconds(31_622_400), "a claim of 1 minute or of 366 days does not run that long")
        let month = try await f.claim(try await f.job("Month.").number, minutes: 43_200)
        found.expect(month.holds(at: f.now + .seconds(2_592_000 - 1)), "a claim of 30 days does not hold through its 30th day")
    }

    public static func J10<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let claim = try await f.claim(job.number, "one", minutes: 10)
        let refusal = await f.refusal { () throws(Job.Refusal) in try await f.claim(job.number, "two") }
        found.expect(refusal == .held(by: "one", until: claim.until), "a claim of a held job is not refused with who holds it and until when: \(String(describing: refusal))")
        f.advance(minutes: 10)
        let status = try await f.status(job.number)
        found.expect(status.holder == nil && status.standing == .open, "a claim that ended holds its job")
        found.expect(!(await f.refuses { () throws(Job.Refusal) in try await f.claim(job.number, "two") }), "another cannot claim a job whose claim ended")
    }
}
