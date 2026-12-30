public import Job
import Product_Macro
public import SQL
import SQL_Macros
public import Time

extension Job.Follow {
    @Memberwise
    @Table("jobDeclarations")
    public struct Declaration: SQL.Table, Hashable, Sendable {
        public let job: Job.Number
        public let number: Number
        @Column("session") public let by: String
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self) public let at: Time.Instant
    }
}

extension Job.Follow.Declaration {
    public static func stands(
        _ job: some SQL.Query.Expression<Job.Number>,
        _ number: some SQL.Query.Expression<Number>,
        at m: Time.Instant
    ) -> some SQL.Query.Expression<Bool> {
        Self.where { $0.job.eq(job) && $0.number.eq(number) && $0.at.lte(#bind(m)) }.exists()
            && !Self.where { $0.job.eq(job) && $0.number.gt(number) && $0.at.lte(#bind(m)) }.exists()
    }
}
