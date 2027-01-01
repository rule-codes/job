#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import JSON
    import Job
    import Testing

    extension Allocations {
        // CEILING: The output buffer belongs to the caller: serialising into reserved space makes no allocation.
        @Test
        func `Job.Refusal.Coder.serialize(_:into:) writes into reserved space`() {
            var buffer: Job.Refusal.Coder.Buffer = []
            buffer.reserveCapacity(4096)
            let refusal = Job.Refusal.unavailable
            Self.record("Job.Refusal.Coder.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do throws(JSON.Error) { try Job.Refusal.Coder().serialize(refusal, into: &buffer) } catch {}
            }
        }
    }
#endif
