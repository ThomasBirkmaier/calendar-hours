import Foundation
import HoursCore

/// What an invented source holds at one moment, with one work calendar “Office”.
///
/// It answers only for the interval that it is asked for.
struct FakeStore: CalendarStore {
    static let work = DeviceCalendar(
        id: CalendarID("office"),
        description: CalendarDescription(title: "Office", account: "Home"),
    )

    var access: CalendarAccess
    var calendars = [work]
    var events: [CalendarEvent]

    func events(in interval: DateInterval, clock: DayClock) -> [CalendarEvent] {
        events.filter { event in
            switch event.time {
            case .timed(let time): time.intersects(interval)
            case .allDay(let days): clock.interval(of: days).intersects(interval)
            }
        }
    }
}
