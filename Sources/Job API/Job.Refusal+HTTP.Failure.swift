public import HTTP
public import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
public import Job

extension Job.Refusal: HTTP.Failure {
    public static func unreachable(_ error: any Swift.Error) -> Self { .unavailable }

    public static func unreadable(_ error: HTTP.Router.Error) -> Self { .unreadable("the request is not one the ledger reads: \(error)") }
}
