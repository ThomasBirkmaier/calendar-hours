import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import Synchronization

/// One work calendar “Office” that is empty until a test creates an event in it, and calendars of
/// clubs without a role.
///
/// It is always asked on Wednesday, 13 January 2027.
final class OfficeSource: CalendarSource {
    private struct Store: CalendarStore {
        let access = CalendarAccess.granted
        var calendars: [DeviceCalendar]
        var events: [CalendarEvent]

        func events(in _: DateInterval, clock _: DayClock) -> [CalendarEvent] { events }
    }

    private static let calendar = DeviceCalendar(
        id: CalendarID("office"),
        description: CalendarDescription(title: "Office", account: "Cloud"),
    )

    let access = CalendarAccess.granted

    private let store: Mutex<Store>
    private let (signals, signal) = AsyncStream.makeStream(of: Void.self)

    /// Creates the calendars.
    ///
    /// - Parameter clubs: How many clubs there are, each with an event at noon. The first one has a
    ///   long name.
    init(clubs: Int = 0) {
        let start = TestClock(.wednesday, hour: 12).now
        let others = (0..<clubs)
            .map { number in
                let title = number == 0 ? "Club of all who sing and play" : "Club \(number)"
                return DeviceCalendar(
                    id: CalendarID("club \(number)"),
                    description: CalendarDescription(title: title, account: "Cloud"),
                )
            }
        let events = others.map { Self.event("Match", in: $0, at: start) }
        store = Mutex(Store(calendars: [Self.calendar] + others, events: events))
    }

    private static func event(
        _ title: String,
        in calendar: DeviceCalendar,
        at start: Date,
    ) -> CalendarEvent {
        let time = CalendarEvent.Time(from: start, to: start + 3_600)
        return CalendarEvent(calendar: calendar.id, title: EventTitle(title), time: time)
    }

    /// Gives the calendar the role work.
    static func choose(in settings: inout SettingsDocument) {
        settings = SettingsDocument()
        settings.assign(.work, to: calendar.description, at: .now)
    }

    /// Creates an event of an hour.
    ///
    /// - Parameters:
    ///   - start: When it begins.
    ///   - isReported: Whether the app hears of it, which it does not while it is suspended.
    func createEvent(at start: Date, isReported: Bool) {
        let event = Self.event("Review", in: Self.calendar, at: start)
        store.withLock { $0.events.append(event) }
        if isReported { signal.yield() }
    }

    /// Changes how long every event takes, or deletes it, as the app hears of it.
    ///
    /// - Parameter change: Returns the new length for the present one, or nil to delete the event.
    func changeEvents(_ change: (Double) -> Double?) {
        store.withLock { store in
            store.events = store.events.compactMap { event in
                guard case .timed(let time) = event.time else { return event }
                return change(time.duration)
                    .map { length in
                        let time = CalendarEvent.Time(from: time.start, to: time.start + length)
                        return CalendarEvent(
                            calendar: event.calendar,
                            title: event.title,
                            time: time,
                        )
                    }
            }
        }
        signal.yield()
    }

    /// Creates an event of an hour in the calendar for work before the app looks at it.
    func createWork(_ title: String, at start: Date) {
        store.withLock { $0.events.append(Self.event(title, in: Self.calendar, at: start)) }
    }

    /// Creates an event of an hour in the calendar of the first club.
    func createMatch(_ title: String, at start: Date) {
        store.withLock { store in
            guard let club = store.calendars.dropFirst().first else { return }
            store.events.append(Self.event(title, in: club, at: start))
        }
    }

    /// Creates the calendar of a club whose only event takes an hour.
    func createClub(_ title: String, playingAt start: Date) {
        let club = DeviceCalendar(
            id: CalendarID(title),
            description: CalendarDescription(title: title, account: "Cloud"),
        )
        store.withLock { store in
            store.calendars.append(club)
            store.events.append(Self.event("Match", in: club, at: start))
        }
    }

    /// Makes the calendar of the first club that of the vacation, with a day of it.
    ///
    /// - Parameters:
    ///   - day: The day.
    ///   - settings: The settings, in which the calendar gets its role.
    func createDayOff(on day: Day, in settings: inout SettingsDocument) {
        store.withLock { store in
            guard let club = store.calendars.dropFirst().first else { return }
            settings.assign(.vacation, to: club.description, at: .now)
            let time = CalendarEvent.Time.allDay(day...day)
            let event = CalendarEvent(calendar: club.id, title: EventTitle("Vacation"), time: time)
            store.events.append(event)
        }
    }

    func requestAccess() -> CalendarAccess { access }

    func snapshot(of days: [ClosedRange<Day>], clock: DayClock) -> Snapshot {
        let time = clock.start(of: .wednesday)
        return store.withLock { Snapshot(of: days, clock: clock, at: time, in: $0) }
    }

    func colors() -> [CalendarID: CGColor] { [:] }

    func changes() -> AsyncStream<Void> { signals }

    deinit {
        signal.finish()
    }
}
