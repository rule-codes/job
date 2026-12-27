#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import ISO_9075_2
    import ISO_9075_3
    import Job
    import Job_Store
    import SQL
    import Testing
    import Time

    private struct Holding: ISO.`9075`.`3`.Connection {
        struct Plain: ISO.`9075`.`2`.Dialect {
            func placeholder(_ position: Ordinal) -> String { "?" }
        }

        let dialect = Plain()
        let job = SQL.Row(["number": .int(1), "text": .text("Write the page"), "added": .null, "opens": .null])

        func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal { 1 }

        func fetchAll<Value>(
            _ statement: ISO.`9075`.`2`.Rendering,
            decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) throws(ISO.`9075`.`3`.Error) -> [Value] {
            statement.sql.contains("ledgerJobs") ? [try decode(job)] : []
        }
    }

    extension Allocations {
        // CEILING: A write allocates the text and the bindings of its statements; numbering its rows adds nothing to them.
        @Test
        func `A write allocates its statements and no more for the numbers it gives`() throws {
            let connection = Holding()
            let moment = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)
            let wanted = [Job.Wanted("Write the page"), Job.Wanted("Revise the page"), Job.Wanted("Print the page")]
            _ = try Job.Write.add(wanted, at: moment, on: connection)
            _ = try Job.Write.claim(1, by: "writer", minutes: 60, at: moment, on: connection)
            _ = try Job.Write.amend(1, by: "writer", text: "Revise the page", at: moment, on: connection)
            Self.record("Job.Write.add(_:at:on:)", expected: 162) {
                do throws(Job.Refusal) { Benchmark.consume(try Job.Write.add(wanted, at: moment, on: connection)) } catch {}
            }
            Self.record("Job.Write.claim(_:by:minutes:at:on:)", expected: 470) {
                do throws(Job.Refusal) { Benchmark.consume(try Job.Write.claim(1, by: "writer", minutes: 60, at: moment, on: connection)) } catch {}
            }
            Self.record("Job.Write.amend(_:by:text:at:on:)", expected: 362) {
                do throws(Job.Refusal) { Benchmark.consume(try Job.Write.amend(1, by: "writer", text: "Revise the page", at: moment, on: connection)) } catch {}
            }
        }
    }
#endif
