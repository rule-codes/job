public import Cardinal
public import ISO_9075_3
public import Job
import Job_SQL
import SQL
import SQL_Macros
public import Time

extension Job {
    public enum Write {}
}

extension Job.Write {
    public static func hold(job number: Job.Number, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job {
        let job = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try Job.Row.where { $0.number.eq(number) }.update { $0.text = $0.text }.execute(c)
            return try Job.Row.where { $0.number.eq(number) }.fetch.one(c)?.job
        }
        guard let job else { throw .notFound }
        return job
    }

    public static func hold(question number: Job.Question.Number, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job.Question {
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try Job.Question.Row.where { $0.number.eq(number) }.update { $0.text = $0.text }.execute(c)
        }
        return try Job.Read.question(number, on: c)
    }

    public static func add(
        _ wanted: [Job.Wanted],
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> [Job] {
        guard let head = wanted.first else { throw .unreadable("an adding names at least one job") }
        guard wanted.allSatisfy({ !$0.text.allSatisfy(\.isWhitespace) }) else { throw .unreadable("a job has a text") }
        guard wanted.allSatisfy({ $0.opens.map { $0 > m } ?? true }) else { throw .unreadable("the time a job opens lies after its adding") }
        let first = try reserve(on: c) { number in Job.Row(Job(number: number, text: head.text, added: m, opens: head.opens)) }
        var latest: Job.Number?
        let jobs = try wanted.map { job throws(Job.Refusal) in
            let number = if let latest { try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try following(latest) } } else { first }
            latest = number
            return Job(number: number, text: job.text, added: m, opens: job.opens)
        }
        let rest = Array(jobs.dropFirst())
        if !rest.isEmpty { try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Row.insert { rest.map(Job.Row.init) }.execute(c) } }
        return jobs
    }

    public static func amend(
        _ number: Job.Number,
        by: String,
        text: String,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Amendment {
        guard !by.isEmpty else { throw .unreadable("an amendment names who wrote it") }
        guard !text.allSatisfy(\.isWhitespace) else { throw .unreadable("an amendment has a text") }
        let job = try hold(job: number, on: c)
        try unheld(number, by: by, at: m, on: c)
        let latest = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try Job.Amendment.Row.where { $0.job.eq(number) }.order { $0.number.desc() }.limit(1).fetch.one(c)
        }
        let replaced = latest?.text ?? job.text
        guard replaced != text else { throw .unreadable("the job has this text already") }
        let row = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            let row = Job.Amendment.Row(job: number, number: try following(latest?.number), by: by, at: m, text: text)
            try Job.Amendment.Row.insert { row }.execute(c)
            return row
        }
        return Job.Amendment(job: number, number: row.number, by: by, at: m, text: text, replaced: replaced)
    }

    public static func claim(
        _ job: Job.Number,
        by: String,
        minutes: Cardinal?,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Claim {
        let minutes = minutes ?? Job.Claim.minutes
        guard !by.isEmpty else { throw .unreadable("a claim names who holds it") }
        guard minutes >= .one, minutes <= Job.Claim.longest else { throw .unreadable("a claim runs from 1 to \(Job.Claim.longest) minutes") }
        _ = try hold(job: job, on: c)
        try unheld(job, by: by, at: m, on: c)
        let until: Time.Instant
        do throws(Time.Instant.Error) {
            until = try m + Time.Minute(Int128(Int(bitPattern: minutes)))
        } catch { throw .unreadable("a claim ends at a time the ledger can hold") }
        let own = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try Job.Claim.Row.where { $0.job.eq(job) && $0.by.eq(by) }.live(at: m).order { $0.number.desc() }.limit(1).fetch.one(c)
        }
        if let own {
            try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Job.Claim.Row.where { $0.job.eq(job) && $0.number.eq(own.number) }.update {
                    $0.until = #bind(until)
                    $0.renewed = #bind(m)
                }.execute(c)
            }
            return Job.Claim(job: job, number: own.number, by: by, claimed: own.claimed, until: until, renewed: m)
        }
        return try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            let claim = Job.Claim(job: job, number: try next(Job.Claim.Row.where { $0.job.eq(job) }.select { $0.number.max() }, on: c), by: by, claimed: m, until: until)
            try Job.Claim.Row.insert { Job.Claim.Row(claim) }.execute(c)
            return claim
        }
    }

    public static func release(
        _ job: Job.Number?,
        by: String,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> [Job.Claim] {
        guard !by.isEmpty else { throw .unreadable("a release names who gives the claim back") }
        if let job { _ = try hold(job: job, on: c) }
        let held = Job.Claim.Row.where { if let job { $0.job.eq(job) && $0.by.eq(by) } else { $0.by.eq(by) } }.live(at: m)
        let claims = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            let claims = try held.order { ($0.job, $0.number) }.fetch.all(c).map(\.claim)
            try held.update { $0.released = #bind(m) }.execute(c)
            return claims
        }
        if job != nil, claims.isEmpty { throw .notFound }
        return claims.map { Job.Claim(job: $0.job, number: $0.number, by: $0.by, claimed: $0.claimed, until: $0.until, released: m, renewed: $0.renewed) }
    }

    public static func report(
        _ job: Job.Number,
        by: String,
        outcome: Job.Report.Outcome,
        summary: String,
        body: String,
        measures: [Job.Measure],
        waits: Job.Report.Waits?,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Report {
        guard !by.isEmpty else { throw .unreadable("a report names who wrote it") }
        guard line(summary) else { throw .unreadable("a report's summary is one line") }
        guard Set(measures.map(\.name)).count == measures.count, !measures.contains(where: \.name.isEmpty) else {
            throw .unreadable("each measure of a report has a name of its own")
        }
        switch waits {
        case .job(let other) where other == job: throw .unreadable("a report does not wait on its own job")
        case .date(let date) where date <= m: throw .unreadable("the date a report waits on lies after the report")
        case .working(let text) where !line(text): throw .unreadable("a report says in one line how the work goes on")
        case _: break
        }
        _ = try hold(job: job, on: c)
        return try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            let number = try next(Job.Report.Row.where { $0.job.eq(job) }.select { $0.number.max() }, on: c)
            let report = Job.Report(job: job, number: number, by: by, at: m, outcome: outcome, summary: summary, body: body, measures: measures, waits: waits)
            try Job.Report.Row.insert { Job.Report.Row(report) }.execute(c)
            let rows = measures.map { Job.Measure.Row(job: job, report: number, name: $0.name, value: $0.value) }
            if !rows.isEmpty { try Job.Measure.Row.insert { rows }.execute(c) }
            if outcome.ends {
                try Job.Claim.Row.where { $0.job.eq(job) && $0.by.eq(by) }.live(at: m).update { $0.released = #bind(m) }.execute(c)
            }
            return report
        }
    }

    public static func ask(
        _ subject: String,
        by: String,
        text: String,
        jobs: [Job.Number],
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Question {
        guard line(subject), !by.isEmpty, !text.allSatisfy(\.isWhitespace) else {
            throw .unreadable("a question names its subject in one line, who asks it and its text")
        }
        let jobs = Set(jobs).sorted()
        try known(jobs, on: c)
        let number = try reserve(on: c) { number in Job.Question.Row(number: number, subject: subject, by: by, asked: m, text: text) }
        let waiting = jobs.map { Job.Question.Waiting(question: number, job: $0) }
        if !waiting.isEmpty { try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Question.Waiting.insert { waiting }.execute(c) } }
        return Job.Question(number: number, subject: subject, by: by, asked: m, text: text, jobs: jobs)
    }

    public static func name(
        _ question: Job.Question.Number,
        jobs: [Job.Number],
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Question {
        let held = try hold(question: question, on: c)
        guard held.open else { throw .unreadable("question \(question) is answered or ended") }
        let jobs = Set(jobs).subtracting(held.jobs).sorted()
        try known(jobs, on: c)
        let waiting = jobs.map { Job.Question.Waiting(question: question, job: $0) }
        if !waiting.isEmpty { try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Question.Waiting.insert { waiting }.execute(c) } }
        return Job.Question(number: held.number, subject: held.subject, by: held.by, asked: held.asked, text: held.text, jobs: held.jobs + jobs)
    }

    public static func answer(
        _ question: Job.Question.Number,
        by: String,
        text: String,
        verdict: Job.Question.Verdict,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Question {
        let held = try hold(question: question, on: c)
        guard !by.isEmpty, !text.allSatisfy(\.isWhitespace) else { throw .unreadable("an answer names who gave it and what they said") }
        guard held.answer == nil else { throw .unreadable("question \(question) is answered") }
        let answer = Job.Question.Answer(question: question, by: by, at: m, text: text, approved: verdict == .accepted)
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Question.Answer.Row.insert { Job.Question.Answer.Row(answer) }.execute(c) }
        return Job.Question(number: held.number, subject: held.subject, by: held.by, asked: held.asked, text: held.text, jobs: held.jobs, answer: answer, ended: held.ended)
    }

    public static func end(
        _ question: Job.Question.Number,
        by: String,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Question {
        let held = try hold(question: question, on: c)
        guard !by.isEmpty else { throw .unreadable("an ending names who ended the question") }
        guard held.ended == nil else { return held }
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Question.Ending.insert { Job.Question.Ending(question: question, by: by, at: m) }.execute(c) }
        return Job.Question(number: held.number, subject: held.subject, by: held.by, asked: held.asked, text: held.text, jobs: held.jobs, answer: held.answer, ended: m)
    }
}

extension Job.Write {
    public static func restate(
        _ question: Job.Question.Number,
        text: String,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Question {
        guard !text.allSatisfy(\.isWhitespace) else { throw .unreadable("a question has a text") }
        let held = try hold(question: question, on: c)
        guard held.open else { throw .unreadable("question \(question) is answered or ended") }
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Question.Row.where { $0.number.eq(question) }.update { $0.text = #bind(text) }.execute(c) }
        return Job.Question(number: held.number, subject: held.subject, by: held.by, asked: held.asked, text: text, jobs: held.jobs)
    }
}

extension Job.Write {
    static func line(_ text: String) -> Bool { !text.allSatisfy(\.isWhitespace) && !text.contains(where: \.isNewline) }

    static func unheld(_ job: Job.Number, by: String, at m: Time.Instant, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) {
        let other = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try Job.Claim.Row.where { $0.job.eq(job) && $0.by.neq(by) }.live(at: m).order { $0.claimed }.limit(1).fetch.one(c)
        }
        if let other { throw .held(by: other.by, until: other.until) }
    }

    static func known(_ jobs: [Job.Number], on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) {
        guard !jobs.isEmpty else { return }
        let found = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try Job.Row.where { $0.number.in(jobs) }.fetch.count(c) }
        guard Int(clamping: found) == jobs.count else { throw .notFound }
    }

    static func next<Tag>(_ largest: some SQL.Statement<Tagged<Tag, Int>?>, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) -> Tagged<Tag, Int> {
        try following(largest.fetch.one(c).flatMap { $0 })
    }

    static func following<Tag>(_ latest: Tagged<Tag, Int>?) throws(ISO.`9075`.`3`.Error) -> Tagged<Tag, Int> {
        let (number, overflow) = (latest?.underlying ?? 0).addingReportingOverflow(1)
        guard !overflow else { throw .execution("no number follows the largest one") }
        return Tagged(number)
    }

    static func reserve(on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable, _ row: (Job.Number) -> Job.Row) throws(Job.Refusal) -> Job.Number {
        for _ in 0..<attempts {
            let added = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Job.Number? in
                let number = try next(Job.Row.select { $0.number.max() }, on: c)
                let candidate = row(number)
                return try Job.Row.insert(values: { candidate }, existing: { $0.number }).changed(c) == 1 ? number : nil
            }
            if let added { return added }
        }
        throw .unavailable
    }

    static func reserve(on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable, _ row: (Job.Question.Number) -> Job.Question.Row) throws(Job.Refusal) -> Job.Question.Number {
        for _ in 0..<attempts {
            let added = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Job.Question.Number? in
                let number = try next(Job.Question.Row.select { $0.number.max() }, on: c)
                let candidate = row(number)
                return try Job.Question.Row.insert(values: { candidate }, existing: { $0.number }).changed(c) == 1 ? number : nil
            }
            if let added { return added }
        }
        throw .unavailable
    }

    static var attempts: Int { 64 }
}
