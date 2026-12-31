import Cardinal
public import Job
import Job_Limit
import Job_SQL
import Job_Schema
import Job_Store

extension Job.Laws {
    public static func J24<Database>(_ f: Fixture<Database>, _ found: inout Found) async throws(Job.Refusal) {
        func standing() async throws(Job.Refusal) -> Job.Limit? {
            try await f.read { c, m throws(ISO.`9075`.`3`.Error) in try Job.Limit.Row.all.standing(of: "starts", at: m).fetch.one(c)?.limit }
        }
        found.expect(try await standing() == nil, "a limit nobody set stands")
        let first = try await f.write { c, m throws(Job.Refusal) in try Job.Write.limit("starts", to: 3, by: "owner", at: m, on: c) }
        _ = try await f.write { c, m throws(Job.Refusal) in try Job.Write.limit("other", to: 9, by: "owner", at: m, on: c) }
        found.expect(try await standing() == first, "the limit of a resource does not read back")
        try f.advance(minutes: 1)
        _ = try await f.write { c, m throws(Job.Refusal) in try Job.Write.limit("starts", to: nil, by: "owner", at: m, on: c) }
        let none = try await standing()
        found.expect(none != nil && none?.value == nil, "a limit that was taken away is not told from one nobody set")
        let earlier = try await f.read { c, _ throws(ISO.`9075`.`3`.Error) in try Job.Limit.Row.all.standing(of: "starts", at: first.at).fetch.one(c)?.limit }
        found.expect(earlier == first, "a limit set later stands at a moment before it")
        found.expect(
            await f.refuses { () throws(Job.Refusal) in try await f.write { c, m throws(Job.Refusal) in try Job.Write.limit("starts", to: Cardinal(UInt.max), by: "owner", at: m, on: c) } },
            "a limit above what the ledger holds is kept"
        )
        found.expect(
            await f.refuses { () throws(Job.Refusal) in try await f.write { c, m throws(Job.Refusal) in try Job.Write.limit(" ", to: 1, by: "owner", at: m, on: c) } },
            "a limit of no resource is kept"
        )
    }
}
