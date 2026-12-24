import Foundation
import HoursCore

/// The calendars of a device with invented events.
struct InventedStore: CalendarStore {
    let access: CalendarAccess
    let calendars: [DeviceCalendar]
    let events: [CalendarEvent]

    func events(in interval: DateInterval, clock: DayClock) -> [CalendarEvent] {
        events.filter { event in
            switch event.time {
            case .timed(let time): time.intersects(interval)
            case .allDay(let days): clock.interval(of: days).intersects(interval)
            }
        }
    }
}
