public import Job

extension Job {
    public struct Check<Subject: Hashable & Sendable>: Hashable, Sendable {
        public let rows: [Row]
        public let isComplete: Bool

        public init(rows: [Row], isComplete: Bool) {
            self.rows = rows
            self.isComplete = isComplete
        }
    }
}

extension Job.Check {
    public func plan(_ jobs: [Job.Cause.Made]) -> Plan {
        var plan = Plan()
        let live = jobs.filter { !$0.isEnded }
        for row in rows {
            let text = row.text(after: jobs)
            if let job = live.first(where: row.names) {
                if !job.isTaken {
                    if job.text != text { plan.amend[job.number] = Wanted(subject: row.subject, text: text) }
                } else {
                    let unlisted = row.unlisted(by: [job])
                    if !unlisted.isEmpty { plan.seen[job.number] = Seen(subject: row.subject, evidence: unlisted) }
                }
                continue
            }
            guard !row.judged(in: jobs) else { continue }
            plan.add.append(Wanted(subject: row.subject, text: text))
        }
        if isComplete { plan.withdraw = live.filter { job in !job.isTaken && !rows.contains { $0.names(job) } }.map { $0.number } }
        return plan
    }
}
