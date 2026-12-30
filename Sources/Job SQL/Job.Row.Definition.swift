public import Job
public import SQL
import SQL_Macros
public import Time

extension Job.Row.Definition {
    public func held(at m: Time.Instant) -> some SQL.Query.Expression<Bool> {
        Job.Claim.Row.where { $0.job.eq(number) }.live(at: m).exists()
    }

    public func reported(_ outcomes: [Job.Report.Outcome], at m: Time.Instant) -> some SQL.Query.Expression<Bool> {
        Job.Report.Row.where { $0.job.eq(number) && $0.outcome.in(outcomes.map { #bind($0, as: Job.Report.Outcome.RawRepresentation.self) }) }
            .newest(at: m).exists()
    }

    public func stands(_ standings: [Job.Standing], at m: Time.Instant) -> some SQL.Query.Expression<Bool> {
        let settling = Job.Report.Outcome.allCases.filter { $0.standing.map(standings.contains) ?? false }
        let unsettled = Job.Report.Outcome.allCases.filter { $0.standing != nil }
        let open = !reported(unsettled, at: m)
        let held = held(at: m)
        return reported(settling, at: m) || (open && held && #bind(standings.contains(.held))) || (open && !held && #bind(standings.contains(.open)))
    }

    public func standing(at m: Time.Instant) -> some SQL.Query.Expression<Job.Standing.RawRepresentation> {
        SQL.Case<Bool, Job.Standing.RawRepresentation>()
            .when(reported([.done], at: m), then: #bind(Job.Standing.done, as: Job.Standing.RawRepresentation.self))
            .when(reported([.blocked], at: m), then: #bind(Job.Standing.blocked, as: Job.Standing.RawRepresentation.self))
            .when(reported([.accepted], at: m), then: #bind(Job.Standing.accepted, as: Job.Standing.RawRepresentation.self))
            .when(reported([.withdrawn], at: m), then: #bind(Job.Standing.withdrawn, as: Job.Standing.RawRepresentation.self))
            .when(held(at: m), then: #bind(Job.Standing.held, as: Job.Standing.RawRepresentation.self))
            .else(#bind(Job.Standing.open, as: Job.Standing.RawRepresentation.self))
    }

    public func text(at m: Time.Instant) -> some SQL.Query.Expression<String> {
        Job.Amendment.Row.where { amendment in
            amendment.job.eq(number) && amendment.at.lte(#bind(m))
                && !Job.Amendment.Row.as(Job.Later.self).where { $0.job.eq(amendment.job) && $0.number.gt(amendment.number) && $0.at.lte(#bind(m)) }.exists()
        }.select { $0.text.max() } ?? text
    }

    public func questioned(at m: Time.Instant) -> some SQL.Query.Expression<Bool> {
        Job.Question.Waiting.where { $0.job.eq(number) && $0.question.in(Job.Question.Row.all.open(at: m).select { $0.number }) }.exists()
    }

    public func latest(at m: Time.Instant) -> SQL.Where<Job.Report.Row> {
        Job.Report.Row.where { $0.job.eq(number) }.newest(at: m)
    }

    public func holder(at m: Time.Instant) -> some SQL.Query.Expression<String?> {
        Job.Claim.Row.where { $0.job.eq(number) }.live(at: m).select { $0.by.max() }
    }

    public func outcome(at m: Time.Instant) -> some SQL.Query.Expression<Job.Report.Outcome.RawRepresentation?> {
        latest(at: m).select { $0.outcome.max() }
    }

    public func summary(at m: Time.Instant) -> some SQL.Query.Expression<String?> {
        latest(at: m).select { $0.summary.max() }
    }

    public func reported(at m: Time.Instant) -> some SQL.Query.Expression<Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?> {
        latest(at: m).select { $0.at.max() }
    }
}
