import Foundation
import HoursCore

/// What the invented source holds at one moment.
struct InventedStore: CalendarStore {
    /// Whether the app may read the events.
    let access: CalendarAccess
    /// The day around which the weeks lie.
    let today: Day
    /// The name of the calendar for work, by which the app may recognise it or not.
    let work: String

    /// The calendars that hold events.
    var calendars: [DeviceCalendar] {
        InventedCalendar.allCases.map { $0 == .office ? $0.onDevice(called: work) : $0.onDevice }
    }

    /// Returns the events that touch an interval.
    func events(in interval: DateInterval, clock: DayClock) -> [CalendarEvent] {
        clock.days(in: interval)
            .flatMap { InventedDay(day: $0, today: today, clock: clock).events }
    }
}
