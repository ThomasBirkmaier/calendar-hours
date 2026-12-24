import Foundation
import HoursCore
import Synchronization

/// A clock that only a test turns.
final class TestClock: Sendable {
    /// The time zone of the test run.
    static let zone = DayClock(timeZone: .current)

    private let time: Mutex<Date>

    /// The time that it shows.
    var now: Date { time.withLock(\.self) }

    /// Creates a clock that stands at an hour of a day.
    init(_ day: Day, hour: Int) {
        time = Mutex(Self.zone.start(of: day) + TimeInterval(hour * 3_600))
    }

    /// Turns the clock on by a number of seconds.
    func go(on seconds: TimeInterval) {
        time.withLock { $0 += seconds }
    }

    /// Turns the clock to an hour of a day.
    func go(to day: Day, hour: Int) {
        time.withLock { $0 = Self.zone.start(of: day) + TimeInterval(hour * 3_600) }
    }

    deinit {
        // Nothing has to be given back.
    }
}
