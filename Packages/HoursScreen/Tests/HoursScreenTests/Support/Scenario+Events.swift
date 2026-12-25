import Foundation
import HoursCore

extension Scenario {
    private static let secondsInMinute = 60.0

    /// The work of each weekday, in minutes since the start of the day: 37.5 hours a week.
    private static let ordinaryWork: [Weekday: [Range<Int>]] = [
        .monday: [at(8, 30)..<at(12, 30), at(13)..<at(17, 30)],
        .tuesday: [at(8, 15)..<at(12, 30), at(13)..<at(16, 15)],
        .wednesday: [at(8, 15)..<at(12, 30), at(13)..<at(16, 45)],
        .thursday: [at(8, 15)..<at(12, 15), at(13)..<at(16, 15)],
        .friday: [at(8, 15)..<at(12, 15), at(13)..<at(15, 15)],
    ]
    /// The weekdays with a commute.
    private static let ordinaryAttendance: Set<Weekday> = [.tuesday, .wednesday, .thursday]

    /// Adds a timed event; the times are minutes since the start of the day.
    mutating func add(
        _ title: String,
        on day: Day,
        _ time: Range<Int>,
        in calendar: String = work,
    ) {
        let start = clock.start(of: day)
        let interval = CalendarEvent.Time(
            from: start + Double(time.lowerBound) * Self.secondsInMinute,
            to: start + Double(time.upperBound) * Self.secondsInMinute,
        )
        events.append(.init(calendar: .init(calendar), title: .init(title), time: interval))
    }

    /// Adds an all-day event.
    mutating func addAllDay(
        _ title: String,
        on days: ClosedRange<Day>,
        in calendar: String = vacation,
    ) {
        events.append(.init(calendar: .init(calendar), title: .init(title), time: .allDay(days)))
    }

    /// Adds a commute in the morning of a day.
    mutating func addCommute(on day: Day) {
        add("Train", on: day, at(7, 15)..<at(8), in: Self.commute)
    }

    /// Adds the work of ordinary days: every weekday with a break at noon, and from Tuesday to
    /// Thursday with a commute.
    mutating func addOrdinaryDays(_ days: ClosedRange<Day>) {
        for day in days {
            for time in Self.ordinaryWork[day.weekday] ?? [] { add("Project", on: day, time) }
            if Self.ordinaryAttendance.contains(day.weekday) { addCommute(on: day) }
        }
    }

    /// Removes a calendar and its events from the device.
    mutating func removeCalendar(_ calendar: String) {
        calendars.removeAll { $0 == calendar }
        events.removeAll { $0.calendar == CalendarID(calendar) }
    }
}

/// Returns the minutes from the start of a day to a time of day.
func at(_ hour: Int, _ minute: Int = 0) -> Int {
    hour * 60 + minute
}
