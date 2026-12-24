import Foundation
import HoursCore
import Synchronization

/// A clock that only a test turns.
final class TestClock: Sendable {
    private static let days = DayClock(timeZone: .current)

    private let time: Mutex<Date>
    private let place = Mutex(TimeZone.current)

    /// The time that it shows.
    var now: Date { time.withLock(\.self) }
    /// The time zone that it is in.
    var zone: TimeZone { place.withLock(\.self) }

    /// Creates a clock that stands at an hour of a day.
    init(_ day: Day, hour: Int) {
        time = Mutex(Self.days.start(of: day) + TimeInterval(hour * 3_600))
    }

    /// Turns the clock on by a number of seconds.
    func go(on seconds: TimeInterval) {
        time.withLock { $0 += seconds }
    }

    /// Turns the clock to an hour of a day.
    func go(to day: Day, hour: Int) {
        time.withLock { $0 = Self.days.start(of: day) + TimeInterval(hour * 3_600) }
    }

    /// Takes the clock to another time zone, where it is the same moment.
    func travel(to zone: TimeZone) {
        place.withLock { $0 = zone }
    }

    deinit {
        // Nothing has to be given back.
    }
}
