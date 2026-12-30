public import Job
public import SQL
import SQL_Macros
public import Time

extension SQL.Where where From == Job.Report.Row {
    public func newest(at m: Time.Instant) -> Self {
        self.where { report in
            report.at.lte(#bind(m))
                && !Job.Report.Row.as(Job.Later.self).where { $0.job.eq(report.job) && $0.number.gt(report.number) && $0.at.lte(#bind(m)) }.exists()
        }
    }
}
