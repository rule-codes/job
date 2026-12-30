public import Job
public import SQL
import SQL_Macros
public import Time

extension SQL.Where where From == Job.Limit {
    public func standing(of resource: String, at m: Time.Instant) -> SQL.SelectOf<Job.Limit> {
        self.where { $0.resource.eq(resource) && $0.at.lte(#bind(m)) }.order { $0.at.desc() }.limit(1)
    }
}
