public import HTTP
public import HTTP_Router_Interface
public import HTTP_Router_JSON
public import Job

extension Job.Ledger: HTTP.Interface {}

extension Job.Ledger.Add: HTTP.Operation {}

extension Job.Ledger.Amend: HTTP.Operation {}

extension Job.Ledger.Claim: HTTP.Operation {}

extension Job.Ledger.Release: HTTP.Operation {}

extension Job.Ledger.Report: HTTP.Operation {}

extension Job.Ledger.Ask: HTTP.Operation {}

extension Job.Ledger.Name: HTTP.Operation {}

extension Job.Ledger.Answer: HTTP.Operation {}

extension Job.Ledger.End: HTTP.Operation {}

extension Job.Ledger.Restate: HTTP.Operation {}

extension Job.Ledger.Status: HTTP.Operation {}

extension Job.Ledger.Jobs: HTTP.Operation {}

extension Job.Ledger.Amendments: HTTP.Operation {}

extension Job.Ledger.Claims: HTTP.Operation {}

extension Job.Ledger.Reports: HTTP.Operation {}

extension Job.Ledger.Question: HTTP.Operation {}

extension Job.Ledger.Questions: HTTP.Operation {}
