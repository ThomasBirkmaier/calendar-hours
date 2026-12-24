import Foundation
import HoursCore

/// A store that a test can change between two of its answers.
///
/// It answers for the days that it is asked for and for no other. As a store of the system may do,
/// it counts an event that ends when they start, or starts when they end, as one of them.
final class ChangingStore: CalendarStore {
    static let office = DeviceCalendar(
        id: CalendarID("office"),
        description: CalendarDescription(title: "Office", account: "Home"),
    )

    /// The answers to each question for the access, of which the last one stays.
    var accesses = [CalendarAccess.granted]
    var calendars = [office]
    var events: [CalendarEvent] = []
    /// What happens while the store looks for events, one step for each time.
    var steps: [(ChangingStore) -> Void] = []
    /// The days that were asked for.
    private(set) var asked: [ClosedRange<Day>] = []

    var access: CalendarAccess {
        accesses.count > 1 ? accesses.removeFirst() : accesses[0]
    }

    func events(on days: ClosedRange<Day>, clock: DayClock) -> FoundEvents {
        asked.append(days)
        if !steps.isEmpty { steps.removeFirst()(self) }
        let start = clock.start(of: days.lowerBound)
        let end = clock.start(of: days.upperBound.advanced(by: 1))
        let found = events.filter { event in
            switch event.time {
            case .timed(let time): time.start <= end && time.end >= start
            case .allDay(let touched): touched.overlaps(days)
            }
        }
        let holders = calendars.filter { calendar in found.contains { $0.calendar == calendar.id } }
        return FoundEvents(found, in: Set(holders))
    }

    /// Adds an event in the first calendar; the times are minutes since the start of the day.
    func add(_ title: String, on day: Day, _ time: Range<Int>) {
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
    func add(_ title: String, at time: CalendarEvent.Time) {
        events += calendars.prefix(1)
            .map { CalendarEvent(calendar: $0.id, title: EventTitle(title), time: time) }
    }

    /// Gives every calendar another identifier, as a full sync of the system can do.
    func renumber() {
        func next(_ id: CalendarID) -> CalendarID { CalendarID("\(id.rawValue)+") }
        calendars = calendars.map { DeviceCalendar(id: next($0.id), description: $0.description) }
        events = events.map { event in
            CalendarEvent(calendar: next(event.calendar), title: event.title, time: event.time)
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
