public import Cardinal
public import Interface
import JSON_Macros
public import SQL

extension Job {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable", "JSON.Coded"], inputAttributes: "@Coded")
    public struct Ledger: Ledger.Interface, Sendable {
        public protocol Interface {
            func add(jobs: [Job.Wanted]) async throws(Job.Refusal) -> [Job]
            func amend(job: Job.Number, by: String, text: String) async throws(Job.Refusal) -> Job.Amendment
            func claim(job: Job.Number, by: String, minutes: Cardinal?) async throws(Job.Refusal) -> Job.Claim
            func release(job: Job.Number?, by: String) async throws(Job.Refusal) -> [Job.Claim]
            func report(
                job: Job.Number,
                by: String,
                outcome: Job.Report.Outcome,
                summary: String,
                body: String,
                measures: [Job.Measure],
                waits: Job.Report.Waits?
            ) async throws(Job.Refusal) -> Job.Report
            func ask(subject: String, by: String, text: String, jobs: [Job.Number]) async throws(Job.Refusal) -> Job.Question
            func name(question: Job.Question.Number, jobs: [Job.Number]) async throws(Job.Refusal) -> Job.Question
            func answer(question: Job.Question.Number, by: String, text: String, approved: Bool) async throws(Job.Refusal) -> Job.Question
            func end(question: Job.Question.Number, by: String) async throws(Job.Refusal) -> Job.Question
            func restate(question: Job.Question.Number, text: String) async throws(Job.Refusal) -> Job.Question
            func status(job: Job.Number) async throws(Job.Refusal) -> Job.Status
            func jobs(numbers: [Job.Number]?, standings: [Job.Standing]?, before: Job.Number?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Line>
            func amendments(job: Job.Number, after: Job.Amendment.Number?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Amendment>
            func claims(job: Job.Number, after: Job.Claim.Number?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Claim>
            func reports(job: Job.Number, after: Job.Report.Number?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Report>
            func question(number: Job.Question.Number) async throws(Job.Refusal) -> Job.Question
            func questions(open: Bool, after: Job.Question.Number?, limit: Cardinal) async throws(Job.Refusal) -> SQL.Page<Job.Question>
        }
    }
}
