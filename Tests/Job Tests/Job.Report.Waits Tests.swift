import JSON
import Job
import Standard_Library_Extensions_Test_Support
import Testing
import Time

@Suite(.hang) struct `Job.Report.Waits Tests` {
    @Test(arguments: [
        ("job 7", Job.Report.Waits.job(7)), ("question 8", .question(8)),
        ("date 1800000000", .date(Time.Instant(secondsSinceUnixEpoch: 1_800_000_000))), ("working on the second page", .working("on the second page")),
    ])
    func `a wait is written as its kind and its value, and reads back`(text: String, waits: Job.Report.Waits) throws {
        #expect(waits.description == text)
        #expect(Job.Report.Waits(text) == waits)
        #expect(try Job.Report.Waits.deserialize(waits.json) == waits)
    }

    @Test(arguments: ["", "job", "job ", "job seven", "question eight", "date tomorrow", "nothing 1"])
    func `a text that names no kind or no value of its kind is no wait`(text: String) {
        #expect(Job.Report.Waits(text) == nil)
        #expect(throws: JSON.Error.typeMismatch(expected: "job, question, date or working and its value", got: text)) { try Job.Report.Waits.deserialize(text.json) }
    }
}
