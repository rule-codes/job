public import Job_Check
public import SQL
import SQL_Macros
public import Time

extension SQL.Where where From == Job.Cause.Row {
    public func about(_ cause: Job.Cause) -> Self {
        self.where { $0.source.eq(cause.source) && $0.subject.eq(cause.subject) && $0.rule.eq(cause.rule) }
    }

    public func open(at m: Time.Instant) -> Self {
        self.where { row in !Job.Row.where { $0.number.eq(row.job) && $0.reported([.accepted, .withdrawn], at: m) }.exists() }
    }

    public func judged(with inputs: String, at m: Time.Instant) -> Self {
        self.where { row in row.inputs.eq(inputs) && Job.Row.where { $0.number.eq(row.job) && $0.reported([.accepted, .withdrawn], at: m) }.exists() }
    }
}
