import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import Synchronization

/// Calendars that remember for each look whether it was on the main thread.
///
/// Its members run where they are called, unlike those of an actor.
final class ThreadSource: CalendarSource {
    private let looks = Mutex<[Bool]>([])

    let access = CalendarAccess.granted

    /// Whether each look was on the main thread.
    var wereOnMainThread: [Bool] {
        looks.withLock(\.self)
    }

    func requestAccess() -> CalendarAccess {
        access
    }

    func snapshot(of days: [ClosedRange<Day>], clock: DayClock) -> Snapshot {
        looks.withLock { $0.append(Thread.isMainThread) }
        return Snapshot(
            of: days,
            clock: clock,
            at: .now,
            in: FakeStore(access: access, events: []),
        )
    }

    func colors() -> [CalendarID: CGColor] {
        looks.withLock { $0.append(Thread.isMainThread) }
        return [:]
    }

    func changes() -> AsyncStream<Void> {
        AsyncStream { $0.finish() }
    }

    deinit {
        // Nothing has to be given back.
    }
}
