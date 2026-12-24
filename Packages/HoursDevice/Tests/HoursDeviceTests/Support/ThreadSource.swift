import Foundation
import HoursCore
import HoursDevice
import Synchronization

/// Calendars that remember for each look whether it was on the main thread.
///
/// Its members run where the reader runs, unlike those of an actor.
final class ThreadSource: CalendarSource {
    private let looks = Mutex<[Bool]>([])

    let access = CalendarAccess.granted

    var calendars: [DeviceCalendar] {
        looks.withLock { $0.append(Thread.isMainThread) }
        return []
    }

    /// Whether each look was on the main thread.
    var wereOnMainThread: [Bool] {
        looks.withLock(\.self)
    }

    func requestAccess() -> CalendarAccess {
        access
    }

    func events(on _: ClosedRange<Day>, clock _: DayClock) -> [CalendarEvent] {
        []
    }

    func changes() -> AsyncStream<Void> {
        AsyncStream { $0.finish() }
    }

    deinit {
        // Nothing has to be given back.
    }
}
