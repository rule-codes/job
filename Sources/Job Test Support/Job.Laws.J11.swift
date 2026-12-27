public import Job
import Job_Schema
import Time_Test_Support

extension Job.Laws {
    public static func J11<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        async let one = f.refusal { () throws(Job.Refusal) in try await f.claim(job.number, "one") }
        async let two = f.refusal { () throws(Job.Refusal) in try await f.claim(job.number, "two") }
        let refusals = await [one, two]
        found.expect(refusals.count { $0 == nil } == 1, "two claims at the same moment do not leave one holder: \(refusals)")
        let claims = try await f.claims(job.number)
        found.expect(claims.count == 1, "two claims at the same moment keep \(claims.count) claims")
        let holder = try await f.status(job.number).holder
        found.expect(holder != nil && holder == claims.first, "the claim that was kept does not hold the job")
        if let holder, let refused = refusals.lazy.compactMap(\.self).first {
            found.expect(refused == .held(by: holder.by, until: holder.until), "the claim that lost is not refused with the holder: \(refused)")
        }
    }

    public static func J12<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let first = try await f.claim(job.number, "one")
        found.expect(first.renewed == nil && first.number == 1, "a first claim is renewed, or is not the job's claim 1")
        try f.advance(minutes: 30)
        let again = try await f.claim(job.number, "one")
        found.expect(again.number == first.number && again.claimed == first.claimed && again.renewed == f.now, "a renewal is not the same claim with the time it was renewed")
        found.expect(try again.until == f.after(seconds: 5400), "a renewal does not hold the job from now")
        found.expect(try await f.claims(job.number) == [again], "a renewal adds a claim, or is not kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.claim(job.number, "two") }, "another renews a claim it does not hold")
        try await f.report(job.number, .partial, waits: .working("on"))
        try f.advance(minutes: 1)
        let after = try await f.claim(job.number, "one")
        found.expect(after.number == first.number && after.claimed == first.claimed && after.renewed == f.now, "a claim is not renewed after a partial report followed it")
        found.expect(try await f.claims(job.number) == [after], "a claim after a partial report is a second claim")
        try await f.report(job.number, .done)
        try f.advance(minutes: 1)
        let next = try await f.claim(job.number, "one")
        found.expect(next.number == 2 && next.renewed == nil && next.claimed == f.now, "a claim given back by an ending report is renewed")
        let other = try await f.job("Other.")
        try await f.claim(other.number, "one")
        let holders = [try await f.status(job.number).holder?.by, try await f.status(other.number).holder?.by]
        found.expect(holders == ["one", "one"], "one holder cannot hold several jobs")
    }

    public static func J13<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let a = try await f.job("A.")
        let b = try await f.job("B.")
        let c = try await f.job("C.")
        found.expect(await f.refusal { () throws(Job.Refusal) in try await f.ledger.release(job: a.number, by: "one") } == .notFound, "a job that is not held is given back")
        try await f.claim(a.number, "one")
        found.expect(await f.refusal { () throws(Job.Refusal) in try await f.ledger.release(job: a.number, by: "two") } == .notFound, "a job is given back by one who does not hold it")
        let released = try await f.ledger.release(job: a.number, by: "one")
        found.expect(released.count == 1 && released.first?.released == f.now, "a released claim does not say when it was given back")
        found.expect(try await f.status(a.number).standing == .open, "a released job is not open again")
        found.expect(try await f.claims(a.number).first?.released == f.now, "a released claim is not kept as given back")
        try await f.claim(a.number, "one")
        try await f.claim(b.number, "one")
        try await f.claim(c.number, "two")
        let all = try await f.ledger.release(job: nil, by: "one")
        found.expect(all.map(\.job) == [a.number, b.number], "a release with no job does not give back every claim of its holder: \(all.map(\.job))")
        found.expect(try await f.status(c.number).holder?.by == "two", "a release with no job gives back another's claim")
        found.expect(try await f.ledger.release(job: nil, by: "one").isEmpty, "a release with no job gives back a claim twice")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.release(job: nil, by: "") }, "a release by nobody is kept")
    }

    public static func J14<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let other = try await f.job("Other.")
        for summary in ["First.", "Second.", "Third."] {
            try await f.report(job.number, .partial, summary: summary, measures: [.init(name: "lines", value: 9), .init(name: "files", value: -4)], waits: .working("on"))
            try f.advance(minutes: 1)
        }
        let reports = try await f.reports(job.number)
        found.expect(reports.map(\.number) == [1, 2, 3] && reports.map(\.summary) == ["First.", "Second.", "Third."], "a job's reports are not numbered oldest first")
        found.expect(try await f.report(other.number, .partial, waits: .working("on")).number == 1, "reports are not numbered within their job")
        found.expect(reports.last?.measures == [.init(name: "files", value: -4), .init(name: "lines", value: 9)], "a report does not keep its measures by name")
        let page = try await f.ledger.reports(job: job.number, after: 1, limit: 1)
        found.expect(page.rows.map(\.number) == [2] && page.more, "a page of reports does not start after the one it names, or does not say more follow")
        func refused(_ summary: String, _ measures: [Job.Measure]) async -> Bool {
            await f.refuses { () throws(Job.Refusal) in try await f.report(job.number, .partial, summary: summary, measures: measures, waits: .working("on")) }
        }
        found.expect(await refused("", []), "an empty summary is kept")
        found.expect(await refused("a\nb", []), "a summary of two lines is kept")
        found.expect(await refused("Did it.", [.init(name: "", value: 1)]), "a measure without a name is kept")
        found.expect(await refused("Did it.", [.init(name: "a", value: 1), .init(name: "a", value: 2)]), "measures that share a name are kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.report(job.number, .done, by: "") }, "a report by nobody is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.report(job.number, .partial, waits: .working("a\nb")) }, "a report that says in two lines how the work goes on is kept")
    }

    public static func J15<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        try await f.claim(job.number, "one")
        try await f.report(job.number, .partial, waits: .working("on"))
        found.expect(try await f.status(job.number).holder?.by == "one", "a partial report ends the claim")
        for outcome in Job.Report.Outcome.allCases where outcome != .partial {
            let each = try await f.job("Ends \(outcome).")
            try await f.claim(each.number, "one")
            try await f.report(each.number, outcome, by: "one")
            found.expect(try await f.status(each.number).holder == nil, "a report \(outcome) keeps its writer's claim")
        }
        let kept = try await f.job("Kept.")
        try await f.claim(kept.number, "one")
        try await f.report(kept.number, .done, by: "two")
        found.expect(try await f.status(kept.number).holder?.by == "one", "a report ends a claim of another than its writer")
    }

    public static func J16<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let sequence: [(Job.Report.Outcome, Job.Standing)] = [
            (.done, .done), (.reopened, .open), (.blocked, .blocked), (.opened, .open), (.accepted, .accepted), (.partial, .open), (.withdrawn, .withdrawn),
        ]
        for (outcome, standing) in sequence {
            try await f.report(job.number, outcome, by: "two", waits: outcome == .partial ? .working("on") : nil)
            found.expect(try await f.status(job.number).standing == standing, "a job whose latest report says \(outcome) does not stand \(standing)")
            let moment = f.now
            let counted = try await f.database.read(lifting: Job.Refusal.self) { c throws(Job.Refusal) in
                try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                    (
                        Int(clamping: try Job.all.stands([standing], at: moment).fetch.count(c)),
                        Int(clamping: try Job.all.stands(Job.Standing.allCases.filter { $0 != standing }, at: moment).fetch.count(c))
                    )
                }
            }
            found.expect(counted == (1, 0), "the condition stands(_:at:) does not find the job \(standing) and in no other standing")
            try f.advance(minutes: 1)
        }
        let held = try await f.job("Held.")
        try await f.claim(held.number)
        try await f.report(held.number, .opened, by: "two")
        found.expect(try await f.status(held.number).standing == .held, "a held job whose latest report opens it again is not held")
    }

    public static func J17<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        for settling in [Job.Report.Outcome.done, .accepted, .withdrawn] {
            let waiting = try await f.job("Waits on \(settling).")
            let other = try await f.job("Settles \(settling).")
            found.expect(await f.refuses { () throws(Job.Refusal) in try await f.report(waiting.number, .blocked, waits: .job(waiting.number)) }, "a report waits on its own job")
            try await f.report(waiting.number, .blocked, waits: .job(other.number))
            found.expect(try await f.status(waiting.number).waits == [.job(other.number)], "a wait on another job does not hold")
            try await f.report(other.number, .partial, waits: .working("on"))
            found.expect(try await f.status(waiting.number).waits == [.job(other.number)], "a wait on a job that is at work does not hold")
            try await f.report(other.number, settling)
            found.expect(try await f.status(waiting.number).waits.isEmpty, "a wait on a job that is \(settling) holds")
        }
        let job = try await f.job("Waits on a date.")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.report(job.number, .blocked, waits: .date(f.now)) }, "a date that does not lie after the report is kept")
        let date = try f.after(seconds: 600)
        try await f.report(job.number, .blocked, waits: .date(date))
        found.expect(try await f.status(job.number).latest?.waits == .date(date), "a report does not keep the date it waits on")
        found.expect(try await f.status(job.number).waits == [.date(date)], "a wait on a date does not hold until that date")
        try f.advance(minutes: 10)
        found.expect(try await f.status(job.number).waits.isEmpty, "a wait on a date holds after it")
    }

    public static func J18<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let a = try await f.job("A.")
        let b = try await f.job("B.")
        let c = try await f.job("C.")
        let question = try await f.ask([b.number, a.number, b.number])
        found.expect(question.jobs == [a.number, b.number] && question.open, "a question's jobs are not kept once each, sorted, or it is not open")
        found.expect(try await f.ledger.question(number: question.number) == question, "a question reads back otherwise than it was asked")
        found.expect(try await f.status(a.number).waits == [.question(question.number)], "a question does not hold the job it names")
        found.expect(try await f.status(c.number).waits.isEmpty, "a question holds a job it does not name")
        let named = try await f.ledger.name(question: question.number, jobs: [c.number, a.number])
        found.expect(named.jobs == [a.number, b.number, c.number], "a naming does not add its jobs to the question once each")
        found.expect(try await f.status(c.number).waits == [.question(question.number)], "a job named later is not held")
        let unknown = await f.refusal { () throws(Job.Refusal) in try await f.ledger.name(question: question.number, jobs: [99]) }
        found.expect(unknown == .notFound, "a naming of a job that the ledger does not hold is not refused as not found: \(String(describing: unknown))")
        let open = try await f.ledger.questions(open: true, after: nil, limit: 10).rows.map(\.number)
        found.expect(open == [question.number], "an open question is not in the list of open questions")
        _ = try await f.ledger.answer(question: question.number, by: "owner", text: "This one.", approved: true)
        found.expect(try await f.status(a.number).waits.isEmpty, "an answered question holds its job")
        found.expect(try await f.ledger.questions(open: true, after: nil, limit: 10).rows.isEmpty, "an answered question is in the list of open questions")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.name(question: question.number, jobs: [a.number]) }, "a naming of an answered question is kept")
        let ended = try await f.ask([a.number], text: "Why?")
        try await f.report(b.number, .blocked, waits: .question(ended.number))
        found.expect(try await f.status(b.number).waits == [.question(ended.number)], "a wait on an open question does not hold")
        _ = try await f.ledger.end(question: ended.number, by: "one")
        let first = try await f.status(a.number).waits
        let second = try await f.status(b.number).waits
        found.expect(first.isEmpty && second.isEmpty, "an ended question holds a job")
        found.expect(try await f.ledger.questions(open: false, after: nil, limit: 10).rows.count == 2, "the list of all questions does not hold every question")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.ask(subject: "a\nb", by: "one", text: "Which?", jobs: []) }, "a question with a subject of two lines is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.ask(subject: "question", by: "", text: "Which?", jobs: []) }, "a question by nobody is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.ask(subject: "question", by: "one", text: " ", jobs: []) }, "a question without a text is kept")
    }

    public static func J19<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let question = try await f.ask([job.number], by: "one")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.answer(question: question.number, by: "one", text: "Mine.", approved: true) }, "the one who asked answers")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.answer(question: question.number, by: "", text: "This one.", approved: true) }, "an answer by nobody is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.answer(question: question.number, by: "owner", text: " ", approved: true) }, "an answer without a text is kept")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.end(question: question.number, by: "") }, "an ending by nobody is kept")
        try f.advance(minutes: 1)
        let answered = try await f.ledger.answer(question: question.number, by: "owner", text: "This one.", approved: false)
        let answer = answered.answer
        found.expect(
            answer == .init(question: question.number, by: "owner", at: f.now, text: "This one.", approved: false),
            "an answer does not keep who, when, what and whether it approves: \(String(describing: answer))"
        )
        found.expect(try await f.ledger.question(number: question.number).answer == answer, "an answer does not read back")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.answer(question: question.number, by: "owner", text: "Again.", approved: true) }, "a question is answered twice")
        let ended = try await f.ledger.end(question: question.number, by: "owner")
        found.expect(ended.answer == answer && ended.ended == f.now && !ended.open, "an ended question loses its answer, or does not say when it ended")
        found.expect(try await f.status(job.number).waits.isEmpty, "an ended question holds its job")
        try f.advance(minutes: 1)
        found.expect(try await f.ledger.end(question: question.number, by: "owner").ended == ended.ended, "ending a question again changes when it ended")
        let both = try await f.ask(text: "Now?").number
        async let one = f.refusal { () throws(Job.Refusal) in try await f.ledger.answer(question: both, by: "owner", text: "Yes.", approved: true) }
        async let two = f.refusal { () throws(Job.Refusal) in try await f.ledger.answer(question: both, by: "editor", text: "No.", approved: false) }
        let refusals = await [one, two].compactMap(\.self)
        found.expect(refusals == [.unreadable("question \(both) is answered")], "of two answers at the same moment not one is kept and the other refused as answered: \(refusals)")
    }

    public static func J20<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        found.expect(await f.refusal { () throws(Job.Refusal) in try await f.job() } == .unavailable, "a failed write is not the refusal unavailable")
        found.expect(await f.refusal { () throws(Job.Refusal) in try await f.status(1) } == .unavailable, "a failed read is not the refusal unavailable")
        guard await f.reinstall() else {
            found.expect(false, "the schema did not install")
            return
        }
        let job = try await f.job()
        _ = try await f.ledger.amend(job: job.number, by: "one", text: "Two.")
        _ = try await f.ledger.amend(job: job.number, by: "one", text: "Three.")
        try await f.claim(job.number)
        try f.advance(minutes: 1)
        try await f.claim(job.number)
        _ = try await f.ledger.release(job: job.number, by: "one")
        try await f.claim(job.number)
        try await f.report(job.number, .partial, measures: [.init(name: "files", value: 1)], waits: .working("on"))
        try await f.report(job.number, .done, measures: [.init(name: "files", value: 2)])
        try await f.report(job.number, .reopened, by: "two")
        let question = try await f.ask([job.number])
        _ = try await f.ledger.answer(question: question.number, by: "owner", text: "Yes.", approved: true)
        _ = try await f.ledger.end(question: question.number, by: "owner")
        let counts = [
            try await f.rows(of: Job.self), try await f.rows(of: Job.Amendment.Row.self), try await f.rows(of: Job.Claim.self),
            try await f.rows(of: Job.Report.Row.self), try await f.rows(of: Job.Measure.Row.self), try await f.rows(of: Job.Question.Row.self),
            try await f.rows(of: Job.Question.Waiting.self), try await f.rows(of: Job.Question.Answer.self), try await f.rows(of: Job.Question.Ending.self),
        ]
        found.expect(counts == [1, 2, 2, 3, 2, 1, 1, 1, 1], "a write removed an earlier row: \(counts)")
        found.expect(try await f.amendments(job.number).map(\.text) == ["Two.", "Three."], "an amendment removes an earlier text")
    }

    public static func J21<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let migrator = Job.Schema.migrator(for: Database.self)
        found.expect(migrator.duplicate == nil, "two migrations share a version")
        found.expect(migrator.names == (0...migrator.names.count).dropFirst().map { "Job \($0)" }, "the migrations are not one per version, in order: \(migrator.names)")
        let job = try await f.job()
        _ = try await f.ledger.amend(job: job.number, by: "one", text: "Two.")
        try await f.claim(job.number)
        try await f.report(job.number, .partial, measures: [.init(name: "files", value: 1)], waits: .working("on"))
        try await f.report(job.number, .blocked, waits: .date(f.after(seconds: 60)))
        let question = try await f.ask([job.number])
        _ = try await f.ledger.answer(question: question.number, by: "owner", text: "Yes.", approved: true)
        _ = try await f.ledger.end(question: question.number, by: "owner")
        let before = try await f.rows(of: Job.self)
        found.expect(await f.reinstall(), "migrating twice fails")
        found.expect(try await f.rows(of: Job.self) == before, "migrating twice changes what is stored")
        let moment = f.now
        let read = await f.refusal { () throws(Job.Refusal) in
            try await f.database.read(lifting: Job.Refusal.self) { c throws(Job.Refusal) in
                try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                    _ = try Job.all.select { ($0.number, $0.text(at: moment), $0.standing(at: moment), $0.held(at: moment), $0.questioned(at: moment)) }.fetch.all(c)
                    _ = try Job.Amendment.Row.all.fetch.all(c)
                    _ = try Job.Claim.all.fetch.all(c)
                    _ = try Job.Report.Row.all.fetch.all(c)
                    _ = try Job.Measure.Row.all.fetch.all(c)
                    _ = try Job.Question.Row.all.fetch.all(c)
                    _ = try Job.Question.Waiting.all.fetch.all(c)
                    _ = try Job.Question.Answer.all.fetch.all(c)
                    _ = try Job.Question.Ending.all.fetch.all(c)
                }
            }
        }
        found.expect(read == nil, "a fresh database does not hold every table and column the ledger reads: \(String(describing: read))")
        found.expect(try await f.status(job.number).job.text == "Two.", "a job does not read back after migrating twice")
    }
}
