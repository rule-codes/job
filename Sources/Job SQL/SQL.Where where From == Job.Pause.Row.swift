public import Job_Pause
public import SQL
import SQL_Macros
public import Time

extension SQL.Where where From == Job.Pause.Row {
    public func live(at m: Time.Instant) -> Self { self.where { $0.at.lte(#bind(m)) && ($0.until.is(nil) || $0.until.gt(#bind(m))) } }
}
