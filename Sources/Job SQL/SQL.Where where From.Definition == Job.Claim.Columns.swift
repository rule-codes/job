public import Job
public import SQL
import SQL_Macros
public import Time

extension SQL.Where where From.Definition: Job.Claim.Columns {
    public func live(at m: Time.Instant) -> Self {
        self.where { $0.claimed.lte(#bind(m)) && $0.until.gt(#bind(m)) && ($0.released.is(nil) || $0.released.gt(#bind(m))) }
    }
}
