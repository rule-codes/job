public import Job
import Job_Schema

extension Job.Laws {
    public static func J23<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let held = try await f.job("Held.").number
        let done = try await f.job("Done.").number
        let open = try await f.job("Open.").number
        try await f.claim(held, "writer", minutes: 60)
        try await f.claim(done, "editor")
        let report = try await f.report(done, .done, by: "editor", summary: "Wrote it.")
        let first = try await f.ledger.jobs(numbers: nil, standings: nil, before: nil, limit: 2)
        found.expect(first.rows.map(\.job) == [open, done] && first.more, "a list of jobs is not newest first, bounded, with more left: \(first.rows.map(\.job))")
        let line = first.rows.last
        found.expect(
            line?.standing == .done && line?.holder == nil && line?.outcome == .done && line?.summary == "Wrote it." && line?.reported == report.at,
            "a line does not give the newest report's outcome, summary and moment: \(String(describing: line))"
        )
        let second = try await f.ledger.jobs(numbers: nil, standings: nil, before: done, limit: 2)
        found.expect(second.rows.map(\.job) == [held] && !second.more, "the page before a job does not hold the older jobs only")
        found.expect(second.rows.first?.holder == "writer" && second.rows.first?.standing == .held, "a line does not name the holder of a live claim")
        found.expect(first.rows.first?.standing == .open && first.rows.first?.outcome == nil, "a job nobody took or reported does not list as open")
        let opened = try await f.ledger.jobs(numbers: nil, standings: [.open], before: nil, limit: 5)
        found.expect(opened.rows.map(\.job) == [open], "a list of open jobs holds others: \(opened.rows.map(\.job))")
        let chosen = try await f.ledger.jobs(numbers: [held, done], standings: [.held], before: nil, limit: 5)
        found.expect(chosen.rows.map(\.job) == [held], "a list of some jobs, held, holds others: \(chosen.rows.map(\.job))")
        try f.advance(minutes: 61)
        let later = try await f.ledger.jobs(numbers: [held], standings: nil, before: nil, limit: 1)
        found.expect(later.rows.first?.holder == nil && later.rows.first?.standing == .open, "a claim that ended still holds its job in the list")
    }
}
