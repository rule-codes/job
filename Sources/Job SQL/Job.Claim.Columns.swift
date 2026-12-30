public import Job
public import SQL
public import Time

extension Job.Claim {
    public protocol Columns {
        associatedtype Claimed: SQL.Query.Expression<Time.Instant.Offset<Time.Epoch.Unix, Time.Second>>
        associatedtype Until: SQL.Query.Expression<Time.Instant.Offset<Time.Epoch.Unix, Time.Second>>
        associatedtype Released: SQL.Query.Expression<Time.Instant.Offset<Time.Epoch.Unix, Time.Second>?>

        var claimed: Claimed { get }
        var until: Until { get }
        var released: Released { get }
    }
}

extension Job.Claim.Row.Definition: Job.Claim.Columns {}
