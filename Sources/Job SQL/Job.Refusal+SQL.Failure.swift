public import ISO_9075_3
public import Job
public import SQL

extension Job.Refusal: SQL.Failure {
    public init(_ error: ISO.`9075`.`3`.Error) {
        self = .unavailable
    }
}
