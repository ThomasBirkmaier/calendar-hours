import Foundation
import HoursCore

/// A store that a test can change before any of its answers.
///
/// It answers for the days that it is asked for and for no other. As a store of the system may do,
/// it counts an event that ends when they start, or starts when they end, as one of them.
final class ChangingStore: CalendarStore {
    /// What the store holds at a moment.
    struct Content {
        static let office = DeviceCalendar(
            id: CalendarID("office"),
            description: CalendarDescription(title: "Office", account: "Home"),
        )

        var access = CalendarAccess.granted
        var calendars = [office]
        var events: [CalendarEvent] = []

        /// Adds an event in the first calendar; the times are minutes since the start of the day.
        mutating func add(_ title: String, on day: Day, _ time: Range<Int>) {
            let start = DayClock(timeZone: .current).start(of: day)
            add(
                title,
                at: CalendarEvent.Time(
                    from: start + Double(time.lowerBound * 60),
                    to: start + Double(time.upperBound * 60),
                ),
            )
        }

        /// Adds an event in the first calendar.
        mutating func add(_ title: String, at time: CalendarEvent.Time) {
            events += calendars.prefix(1)
                .map { CalendarEvent(calendar: $0.id, title: EventTitle(title), time: time) }
        }

        /// Gives every calendar another identifier, as a full sync of the system can do.
        mutating func renumber() {
            func next(_ id: CalendarID) -> CalendarID { CalendarID("\(id.rawValue)+") }
            calendars = calendars.map { .init(id: next($0.id), description: $0.description) }
            events = events.map { event in
                CalendarEvent(calendar: next(event.calendar), title: event.title, time: event.time)
            }
        }
    }

    var content = Content()
    /// The changes that come right before the answer to a question, by its number from 1.
    var changes: [Int: (inout Content) -> Void] = [:]
    /// The number of questions so far.
    private(set) var questions = 0
    /// The days whose events were asked for.
    private(set) var days: [ClosedRange<Day>] = []

    var access: CalendarAccess {
        answer().access
    }

    var calendars: [DeviceCalendar] {
        answer().calendars
    }

    func events(on days: ClosedRange<Day>, clock: DayClock) -> FoundEvents {
        self.days.append(days)
        let held = answer()
        let start = clock.start(of: days.lowerBound)
        let end = clock.start(of: days.upperBound.advanced(by: 1))
        let found = held.events.filter { event in
            switch event.time {
            case .timed(let time): time.start <= end && time.end >= start
            case .allDay(let touched): touched.overlaps(days)
            }
        }
        let holders = held.calendars
            .filter { calendar in found.contains { $0.calendar == calendar.id } }
        return FoundEvents(found, in: Set(holders))
    }

    private func answer() -> Content {
        questions += 1
        changes[questions]?(&content)
        return content
    }

    deinit {
        // Nothing has to be given back.
    }
}
