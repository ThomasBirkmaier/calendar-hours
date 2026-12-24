import Foundation
import HoursCore

/// Calendars of several accounts without a single event.
struct QuietStore: CalendarStore {
    let access = CalendarAccess.granted
    let calendars: [DeviceCalendar]

    /// Creates calendars from their titles and accounts, with both together as the identifier.
    init(_ calendars: [CalendarDescription]) {
        self.calendars = calendars.map { calendar in
            DeviceCalendar(
                id: CalendarID("\(calendar.title), \(calendar.account)"),
                description: calendar,
            )
        }
    }

    func events(in _: DateInterval, clock _: DayClock) -> [CalendarEvent] { [] }
}
