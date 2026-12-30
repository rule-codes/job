public import Job
import Job_SQL
public import SQL
import SQL_Macros
public import Time

extension SQL.Where where From == Job.Follow {
    public func standing(at m: Time.Instant) -> Self { self.where { Job.Follow.Declaration.stands($0.job, $0.declaration, at: m) } }

    public func waiting(at m: Time.Instant) -> Self {
        standing(at: m).where { follow in !Job.Row.where { $0.number.eq(follow.earlier) && $0.reported([.accepted, .withdrawn], at: m) }.exists() }
    }
}
