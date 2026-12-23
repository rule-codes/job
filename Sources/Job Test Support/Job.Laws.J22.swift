public import Job

extension Job.Laws {
    public static func J22<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        let job = try await f.job()
        let question = try await f.ask([job.number], by: "one", text: "Which?")
        let restated = try await f.ledger.restate(question: question.number, text: "Which one, now?")
        found.expect(restated.text == "Which one, now?" && restated.jobs == [job.number], "a restated question does not keep its new text and its jobs")
        found.expect(try await f.ledger.question(number: question.number).text == "Which one, now?", "a restated text does not read back")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.restate(question: question.number, text: " ") }, "a text of white space is kept")
        found.expect(
            await f.refusal { () throws(Job.Refusal) in try await f.ledger.restate(question: Job.Question.Number(question.number.underlying + 1), text: "Who?") } == .notFound,
            "a question the ledger does not hold is restated"
        )
        _ = try await f.ledger.answer(question: question.number, by: "owner", text: "This one.", approved: true)
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.restate(question: question.number, text: "Another?") }, "an answered question is restated")
        let other = try await f.ask([job.number], by: "one", text: "And?")
        _ = try await f.ledger.end(question: other.number, by: "owner")
        found.expect(await f.refuses { () throws(Job.Refusal) in try await f.ledger.restate(question: other.number, text: "Another?") }, "an ended question is restated")
    }
}
