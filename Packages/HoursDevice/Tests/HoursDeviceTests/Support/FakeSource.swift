import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import Synchronization

/// Calendars that a test changes, with one work calendar “Office”.
actor FakeSource: CalendarSource {
    /// The colour of “Office”.
    static let color = CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 1)

    /// The number of times that the source was asked for a snapshot.
    private(set) var reads = 0
    /// The time of the last snapshot.
    private(set) var lastTime = Date.distantPast

    private let store: Mutex<FakeStore>
    private var silentAccess: CalendarAccess?
    private var gate: CheckedContinuation<Void, Never>?
    private var isHeld = false
    private let (signals, signal) = AsyncStream.makeStream(of: Void.self)

    nonisolated var access: CalendarAccess {
        store.withLock(\.access)
    }

    init(access: CalendarAccess = .granted) {
        store = Mutex(FakeStore(access: access, events: []))
    }

    /// Returns settings in which “Office” has the role work.
    static func settings() -> SettingsDocument {
        var settings = SettingsDocument()
        settings.assign(.work, to: FakeStore.work.description, at: .now)
        return settings
    }

    func requestAccess() -> CalendarAccess {
        store.withLock { store in
            if store.access == .undecided { store.access = .granted }
            return store.access
        }
    }

    func snapshot(of days: [ClosedRange<Day>], clock: DayClock) async -> Snapshot {
        reads += 1
        if let silentAccess { store.withLock { $0.access = silentAccess } }
        silentAccess = nil
        let snapshot = store.withLock { Snapshot(of: days, clock: clock, at: .now, in: $0) }
        lastTime = snapshot.time
        if isHeld {
            isHeld = false
            await withCheckedContinuation { gate = $0 }
        }
        return snapshot
    }

    func colors() -> [CalendarID: CGColor] {
        [FakeStore.work.id: Self.color]
    }

    nonisolated func changes() -> AsyncStream<Void> {
        signals
    }

    /// Adds a work event of an hour on Monday, 11 January 2027, and reports the change.
    func addEvent() {
        store.withLock { store in
            let start = DayClock.current.time(on: .monday, 9 + store.events.count)
            let time = CalendarEvent.Time(from: start, to: start + 3_600)
            store.events.append(
                CalendarEvent(calendar: FakeStore.work.id, title: EventTitle("Review"), time: time)
            )
        }
        signal.yield()
    }

    /// Adds a sick day on Monday, 11 January 2027, and reports the change.
    func addSickDay() {
        let sickDay = CalendarEvent(
            calendar: FakeStore.work.id,
            title: EventTitle("Sick"),
            time: .allDay(.monday ... .monday),
        )
        store.withLock { $0.events.append(sickDay) }
        signal.yield()
    }

    /// Changes the access and reports the change.
    func change(access: CalendarAccess) {
        store.withLock { $0.access = access }
        signal.yield()
    }

    /// Changes the access right before the next answer and reports nothing.
    func changeSilently(access: CalendarAccess) {
        silentAccess = access
    }

    /// Waits until the source was asked more often than before.
    func untilRead(after earlier: Int = 0) async throws {
        while reads <= earlier { try await Task.sleep(for: .milliseconds(5)) }
    }

    /// Lets the next answer arrive only after `release`, as it was when it was asked for.
    func hold() {
        isHeld = true
    }

    func release() {
        isHeld = false
        gate?.resume()
        gate = nil
    }
}
