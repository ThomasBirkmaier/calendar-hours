import EventKit
import HoursCore

extension CalendarEvent {
    /// Creates the event from what EventKit holds, or nil when it does not take place or takes
    /// place without the user.
    init?(_ event: EKEvent, clock: DayClock) {
        guard event.status != .canceled, !event.isDeclined, let calendar = event.calendar,
            let start = event.startDate, let end = event.endDate
        else { return nil }
        self.init(
            calendar: CalendarID(calendar.calendarIdentifier),
            title: EventTitle(event.title ?? ""),
            time: Time(from: start, to: end, isAllDay: event.isAllDay, clock: clock),
        )
    }
}

extension CalendarEvent.Time {
    /// Creates the time from the start and the end that EventKit gives an event.
    ///
    /// An all-day event ends in the last second of its last day. Its days are counted, because days
    /// on which the clocks change have another length. A missing time zone does not make an event
    /// all-day, as it also stands for a time of day that is the same everywhere.
    init(from start: Date, to end: Date, isAllDay: Bool, clock: DayClock) {
        if isAllDay {
            self = .allDay(clock.days(in: DateInterval(start: start, end: max(start, end))))
        } else {
            self.init(from: start, to: end)
        }
    }
}

extension DeviceCalendar {
    /// Creates the calendar from what EventKit holds.
    init(_ calendar: EKCalendar) {
        self.init(
            id: CalendarID(calendar.calendarIdentifier),
            description: CalendarDescription(
                title: calendar.title,
                account: calendar.source?.title ?? "",
            ),
        )
    }
}
