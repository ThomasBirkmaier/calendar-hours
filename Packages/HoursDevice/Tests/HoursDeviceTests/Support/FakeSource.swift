import Foundation
import HoursCore
import HoursDevice

/// Calendars that a test changes, with one work calendar “Office”.
actor FakeSource: CalendarSource {
    /// The number of times that the source was asked for a snapshot.
    private(set) var reads = 0

    private var store: FakeStore
    private var gate: CheckedContinuation<Void, Never>?
    private var isHeld = false
    private let (signals, signal) = AsyncStream.makeStream(of: Void.self)

    var access: CalendarAccess {
        store.access
    }

    init(access: CalendarAccess = .granted) {
        store = FakeStore(access: access, events: [])
    }

    /// Returns settings in which “Office” has the role work.
    static func settings() -> SettingsDocument {
        var settings = SettingsDocument()
        settings.assign(.work, to: FakeStore.work.description, at: .now)
        return settings
    }

    func requestAccess() -> CalendarAccess {
        if store.access == .undecided { store.access = .granted }
        return store.access
    }

    func snapshot(of days: [ClosedRange<Day>], clock: DayClock) async -> Snapshot {
        reads += 1
        let snapshot = Snapshot(of: days, clock: clock, at: .now, in: store)
        if isHeld {
            isHeld = false
            await withCheckedContinuation { gate = $0 }
        }
        return snapshot
    }

    nonisolated func changes() -> AsyncStream<Void> {
        signals
    }

    /// Adds a work event of an hour on Monday, 11 January 2027, and reports the change.
    func addEvent() {
        let start = DayClock.current.time(on: .monday, 9 + store.events.count)
        let time = CalendarEvent.Time(from: start, to: start + 3_600)
        store.events.append(
            CalendarEvent(calendar: FakeStore.work.id, title: EventTitle("Review"), time: time)
        )
        signal.yield()
    }

    /// Changes the access and reports the change.
    func change(access: CalendarAccess) {
        store.access = access
        signal.yield()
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
