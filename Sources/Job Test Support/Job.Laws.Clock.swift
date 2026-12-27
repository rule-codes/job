public import Job
import Synchronization
public import Time_Test_Support

extension Job.Laws {
    public final class Clock: Sendable {
        // SAFETY: the laws read and move the moment from several tasks at once; a mutex over one value is the least that keeps it whole.
        let moment: Mutex<Time.Instant>

        public init(_ start: Time.Instant) { moment = Mutex(start) }
    }
}

extension Job.Laws.Clock {
    public var now: Time.Instant { moment.withLock { $0 } }

    public func after<Unit: Time.Unit>(_ quantity: Unit) throws(Job.Refusal) -> Time.Instant { try Self.moment(quantity, after: now) }

    public func advance<Unit: Time.Unit>(_ quantity: Unit) throws(Job.Refusal) {
        try moment.withLock { moment throws(Job.Refusal) in moment = try Self.moment(quantity, after: moment) }
    }

    private static func moment<Unit: Time.Unit>(_ quantity: Unit, after start: Time.Instant) throws(Job.Refusal) -> Time.Instant {
        do throws(Time.Instant.Error) { return try start + quantity } catch { throw .unreadable("the clock of the laws does not reach that moment: \(error)") }
    }
}
