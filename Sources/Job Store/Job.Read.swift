public import ISO_9075_3
public import Job
import Job_SQL
import SQL
import SQL_Macros
public import Time

extension Job {
    public enum Read {}
}

extension Job.Read {
    public static func status(_ number: Job.Number, at m: Time.Instant, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job.Status {
        let status = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Job.Status? in
            let chosen = Job.Row.where { $0.number.eq(number) }
            guard let job = try chosen.fetch.one(c)?.job, let read = try chosen.select({ ($0.text(at: m), $0.standing(at: m)) }).fetch.one(c) else {
                return nil
            }
            let holder = try Job.Claim.Row.where { $0.job.eq(number) }.live(at: m).order { $0.claimed.desc() }.limit(1).fetch.one(c)?.claim
            let newest = try Job.Report.Row.where { $0.job.eq(number) }.newest(at: m).fetch.one(c)
            let latest = try newest.map { report throws(ISO.`9075`.`3`.Error) in
                report.report(measures: try Job.Measure.Row.where { $0.job.eq(number) && $0.report.eq(report.number) }.order { $0.name }.fetch.all(c).map(\.measure))
            }
            var waits: [Job.Report.Waits] = []
            if let opens = job.opens, opens > m { waits.append(.date(opens)) }
            switch newest?.waited {
            case .job(let other):
                let settled = try Job.Row.where { $0.number.eq(other) }.stands([.done, .accepted, .withdrawn], at: m).fetch.exists(c)
                if !settled { waits.append(.job(other)) }

            case .question(let question):
                if try Job.Question.Row.where({ $0.number.eq(question) }).open(at: m).fetch.exists(c) { waits.append(.question(question)) }

            case .date(let date) where date > m: waits.append(.date(date))
            case .date, .working, nil: break
            }
            let open = Job.Question.Row.all.open(at: m).select { $0.number }
            let questions = try Job.Question.Waiting.where { $0.job.eq(number) && $0.question.in(open) }.order { $0.question }.select { $0.question }.fetch.all(c)
            for question in questions where !waits.contains(.question(question)) { waits.append(.question(question)) }
            return Job.Status(
                job: job.with(text: read.0),
                standing: read.1,
                holder: holder,
                latest: latest,
                waits: waits
            )
        }
        guard let status else { throw .notFound }
        return status
    }

    public static func amendments(
        of job: Job.Number,
        after: Job.Amendment.Number?,
        limit: Cardinal,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Page<Job.Amendment> {
        let page = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Job.Page<Job.Amendment>? in
            guard let added = try Job.Row.where({ $0.number.eq(job) }).select({ $0.text }).fetch.one(c) else { return nil }
            let page = try Job.Amendment.Row.where { $0.job.eq(job) }.fetch.page(c, unique: { $0.number.asc() }, after: after, limit: limit).page
            guard let first = page.rows.first else { return Job.Page(rows: [], more: false) }
            let before = try Job.Amendment.Row.where { $0.job.eq(job) && $0.number.lt(first.number) }.order { $0.number.desc() }.limit(1).select { $0.text }.fetch.one(c) ?? added
            let replaced = [before] + page.rows.dropLast().map(\.text)
            let amendments = zip(page.rows, replaced).map { row, replaced in
                Job.Amendment(job: row.job, number: row.number, by: row.by, at: row.at, text: row.text, replaced: replaced)
            }
            return Job.Page(rows: amendments, more: page.more)
        }
        guard let page else { throw .notFound }
        return page
    }

    public static func jobs(
        numbers: [Job.Number]?,
        standings: [Job.Standing]?,
        before: Job.Number?,
        limit: Cardinal,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Page<Job.Line> {
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            var chosen = Job.Row.all.made(at: m)
            if let numbers { chosen = chosen.where { $0.number.in(numbers) } }
            if let standings { chosen = chosen.stands(standings, at: m) }
            return try chosen.select { Job.Line.Row.columns(of: $0, at: m) }.fetch.page(c, unique: { $0.number.desc() }, after: before, limit: limit).page.page(\.line)
        }
    }

    public static func claims(
        of job: Job.Number,
        after: Job.Claim.Number?,
        limit: Cardinal,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Page<Job.Claim> {
        let page = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Job.Page<Job.Claim>? in
            guard try Job.Row.where({ $0.number.eq(job) }).fetch.exists(c) else { return nil }
            return try Job.Claim.Row.where { $0.job.eq(job) }.fetch.page(c, unique: { $0.number.asc() }, after: after, limit: limit).page.page(\.claim)
        }
        guard let page else { throw .notFound }
        return page
    }

    public static func reports(
        of job: Job.Number,
        after: Job.Report.Number?,
        limit: Cardinal,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Page<Job.Report> {
        let found = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Job.Page<Job.Report>? in
            guard try Job.Row.where({ $0.number.eq(job) }).fetch.exists(c) else { return nil }
            let page = try Job.Report.Row.where { $0.job.eq(job) }.fetch.page(c, unique: { $0.number.asc() }, after: after, limit: limit).page
            let numbers = page.rows.map(\.number)
            let measures = try Job.Measure.Row.where { $0.job.eq(job) && $0.report.in(numbers) }.order { ($0.report, $0.name) }.fetch.all(c)
            let measured = Dictionary(grouping: measures, by: \.report)
            return Job.Page(rows: page.rows.map { $0.report(measures: (measured[$0.number] ?? []).map(\.measure)) }, more: page.more)
        }
        guard let found else { throw .notFound }
        return found
    }

    public static func question(_ number: Job.Question.Number, on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Job.Refusal) -> Job.Question {
        let found = try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try questions(Job.Question.Row.where { $0.number.eq(number) }, after: nil, limit: 1, on: c).rows.first
        }
        guard let found else { throw .notFound }
        return found
    }

    public static func questions(
        settled: Job.Question.Settled,
        after: Job.Question.Number?,
        limit: Cardinal,
        at m: Time.Instant,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Job.Refusal) -> Job.Page<Job.Question> {
        try Job.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            let chosen = Job.Question.Row.all
            return try questions(settled == .included ? chosen : chosen.open(at: m), after: after, limit: limit, on: c)
        }
    }

    static func questions(
        _ chosen: SQL.Where<Job.Question.Row>,
        after: Job.Question.Number?,
        limit: Cardinal,
        on c: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> Job.Page<Job.Question> {
        let page = try chosen.fetch.page(c, unique: { $0.number.asc() }, after: after, limit: limit).page
        let numbers = page.rows.map(\.number)
        let waiting = try Job.Question.Waiting.where { $0.question.in(numbers) }.order { ($0.question, $0.job) }.fetch.all(c)
        let answers = try Job.Question.Answer.Row.where { $0.question.in(numbers) }.fetch.all(c)
        let endings = try Job.Question.Ending.where { $0.question.in(numbers) }.fetch.all(c)
        let jobs = Dictionary(grouping: waiting, by: \.question)
        let answered = Dictionary(grouping: answers, by: \.question)
        let ended = Dictionary(grouping: endings, by: \.question)
        let questions = page.rows.map { row in
            Job.Question(
                number: row.number,
                subject: row.subject,
                by: row.by,
                asked: row.asked,
                text: row.text,
                jobs: (jobs[row.number] ?? []).map(\.job),
                answer: answered[row.number]?.first?.answer,
                ended: ended[row.number]?.first?.at
            )
        }
        return Job.Page(rows: questions, more: page.more)
    }
}
