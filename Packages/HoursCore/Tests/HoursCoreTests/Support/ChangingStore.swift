import Foundation
import HoursCore

/// A store that a test can change before any of its answers.
///
/// It answers for the interval that it is asked for and for no other. As a store of the system may
/// do, it counts an event that ends when it starts, or starts when it ends, as one that touches it,
/// and of an interval of more than four years it looks only at the first four.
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

    private static let fourYears = 1_461.0 * 86_400

    var content = Content()
    /// The changes that come right before the answer to a question, by its number from 1.
    var changes: [Int: (inout Content) -> Void] = [:]
    /// The number of questions so far.
    private(set) var questions = 0
    /// The intervals whose events were asked for.
    private(set) var intervals: [DateInterval] = []

    var access: CalendarAccess {
        answer().access
    }

    var calendars: [DeviceCalendar] {
        answer().calendars
    }

    func events(in wanted: DateInterval, clock: DayClock) -> [CalendarEvent] {
        intervals.append(wanted)
        let seconds = min(wanted.duration, Self.fourYears)
        let interval = DateInterval(start: wanted.start, duration: seconds)
        return answer().events
            .filter { event in
                switch event.time {
                case .timed(let time): time.intersects(interval)
                case .allDay(let days): clock.interval(of: days).intersects(interval)
                }
            }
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
