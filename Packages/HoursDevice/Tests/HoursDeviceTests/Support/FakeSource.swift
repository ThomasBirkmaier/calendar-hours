import Foundation
import HoursCore
import HoursDevice

/// Calendars that a test changes, with one work calendar “Office”.
actor FakeSource: CalendarSource {
    static let work = DeviceCalendar(
        id: CalendarID("office"),
        description: CalendarDescription(title: "Office", account: "Home"),
    )

    private(set) var access: CalendarAccess
    let calendars: [DeviceCalendar]
    /// The number of times that the events were read.
    private(set) var reads = 0

    private var events: [CalendarEvent] = []
    private var gate: CheckedContinuation<Void, Never>?
    private var isHeld = false
    private let (signals, signal) = AsyncStream.makeStream(of: Void.self)

    init(access: CalendarAccess = .granted, calendars: [DeviceCalendar] = [work]) {
        self.access = access
        self.calendars = calendars
    }

    /// Returns settings in which “Office” has the role work.
    static func settings() -> SettingsDocument {
        var settings = SettingsDocument()
        settings.assign(.work, to: work.description, at: .now)
        return settings
    }

    func requestAccess() -> CalendarAccess {
        if access == .undecided { access = .granted }
        return access
    }

    func events(on _: ClosedRange<Day>, clock _: DayClock) async -> [CalendarEvent] {
        reads += 1
        if isHeld { await withCheckedContinuation { gate = $0 } }
        return events
    }

    nonisolated func changes() -> AsyncStream<Void> {
        signals
    }

    /// Adds a work event of an hour on Monday, 11 January 2027, and reports the change.
    func addEvent() {
        let start = DayClock.current.time(on: .monday, 9 + events.count)
        let time = CalendarEvent.Time(from: start, to: start + 3_600)
        events.append(
            CalendarEvent(calendar: Self.work.id, title: EventTitle("Review"), time: time)
        )
        signal.yield()
    }

    /// Changes the access and reports the change.
    func change(access: CalendarAccess) {
        self.access = access
        signal.yield()
    }

    /// Waits until the events were read more often than before.
    func untilRead(after earlier: Int = 0) async throws {
        while reads <= earlier { try await Task.sleep(for: .milliseconds(5)) }
    }

    /// Lets the next look at the events wait until `release`.
    func hold() {
        isHeld = true
    }

    func release() {
        isHeld = false
        gate?.resume()
        gate = nil
    }
}
