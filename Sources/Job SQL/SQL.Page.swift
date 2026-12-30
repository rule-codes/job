public import JSON
public import Job
public import SQL

extension SQL.Page {
    public func page<Value: JSON.Coded & Hashable & Sendable>(_ value: (Row) -> Value) -> Job.Page<Value> {
        Job.Page(rows: rows.map(value), more: more)
    }
}
