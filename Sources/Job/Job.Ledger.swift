public import Interface
import JSON_Macros
public import SQL

extension Job {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable", "JSON.Coded"], inputAttributes: "@Coded")
    public struct Ledger: Ledger.Interface, Sendable {
        public protocol Interface {
            func add(jobs: [Job.Wanted]) async throws(Job.Refusal) -> [Job]
            func amend(job: Int, by: String, text: String) async throws(Job.Refusal) -> Job.Amendment
            func claim(job: Int, by: String, minutes: Int?) async throws(Job.Refusal) -> Job.Claim
            func release(job: Int?, by: String) async throws(Job.Refusal) -> [Job.Claim]
            func report(
                job: Int,
                by: String,
                outcome: Job.Report.Outcome,
                summary: String,
                body: String,
                measures: [Job.Measure],
                waits: Job.Report.Waits?
            ) async throws(Job.Refusal) -> Job.Report
            func ask(subject: String, by: String, text: String, jobs: [Int]) async throws(Job.Refusal) -> Job.Question
            func name(question: Int, jobs: [Int]) async throws(Job.Refusal) -> Job.Question
            func answer(question: Int, by: String, text: String, approved: Bool) async throws(Job.Refusal) -> Job.Question
            func end(question: Int, by: String) async throws(Job.Refusal) -> Job.Question
            func restate(question: Int, text: String) async throws(Job.Refusal) -> Job.Question
            func status(job: Int) async throws(Job.Refusal) -> Job.Status
            func jobs(numbers: [Int]?, standings: [Job.Standing]?, before: Int?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Line>
            func amendments(job: Int, after: Int?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Amendment>
            func claims(job: Int, after: Int?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Claim>
            func reports(job: Int, after: Int?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Report>
            func question(number: Int) async throws(Job.Refusal) -> Job.Question
            func questions(open: Bool, after: Int?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Question>
        }
    }
}
