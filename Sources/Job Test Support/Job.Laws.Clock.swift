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

    public func advance(seconds: Int64) {
        moment.withLock { moment in
            let later = moment + .seconds(seconds)
            moment = later
        }
    }
}
