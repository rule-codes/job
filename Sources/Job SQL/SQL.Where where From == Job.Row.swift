public import Job
public import SQL
import SQL_Macros
public import Time

extension SQL.Where where From == Job.Row {
    public func made(at m: Time.Instant) -> Self {
        self.where { $0.added.is(nil) || $0.added.lte(#bind(m)) }
    }

    public func stands(_ standings: [Job.Standing], at m: Time.Instant) -> Self {
        self.where { $0.stands(standings, at: m) }
    }
}
