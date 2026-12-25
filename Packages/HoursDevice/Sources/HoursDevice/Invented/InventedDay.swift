import Foundation
import HoursCore

/// The invented events of one day, which depend only on the day and on today.
///
/// All weeks up to the week of today look alike, except for a holiday three weeks before it and a
/// day of vacation in the week before it. The days after it are still open, except for a week of
/// vacation two weeks later.
struct InventedDay {
    /// The times of day of the events, in hours since midnight.
    private enum Hours {
        static let wayThere = 7.25...8.0
        static let morning = 8.25...12.25
        static let review = 11.0...12.25
        static let afternoon = 13.0...17.25
        static let wayBack = 17.5...18.25
        static let run = 18.5...19.5
        static let longRun = 9.5...11.0
        static let study = 18.5...21.5
        static let choir = 19.0...21.0
        static let garden = 14.0...15.5
    }

    /// An event at a fixed time of day.
    private struct Slot {
        let title: String
        let calendar: InventedCalendar
        let hours: ClosedRange<Double>
    }

    private static let atHome = [
        Slot(title: "Project work", calendar: .work, hours: Hours.morning),
        Slot(title: "Project work", calendar: .work, hours: Hours.afternoon),
    ]
    private static let onSite =
        atHome + [
            Slot(title: InventedSource.commute, calendar: .work, hours: Hours.wayThere),
            Slot(title: "Review", calendar: .work, hours: Hours.review),
            Slot(title: InventedSource.commute, calendar: .work, hours: Hours.wayBack),
        ]
    private static let run = Slot(title: "Running", calendar: .training, hours: Hours.run)
    private static let longRun = Slot(title: "Running", calendar: .training, hours: Hours.longRun)
    private static let study = Slot(title: "Course", calendar: .study, hours: Hours.study)
    private static let choir = Slot(title: "Rehearsal", calendar: .choir, hours: Hours.choir)
    private static let garden = Slot(title: "Garden", calendar: .garden, hours: Hours.garden)

    private static let holidayWeek = -3
    private static let dayOffWeek = -1
    private static let vacationWeek = 2
    private static let secondsInHour = 3_600.0

    /// The day of the events.
    let day: Day
    /// The day that the invented calendars belong to.
    let today: Day
    /// The clock of the time zone in which the times of day are meant.
    let clock: DayClock

    /// The events that start on the day.
    var events: [CalendarEvent] {
        if isHoliday { return [allDay(InventedSource.holiday, in: .holidays)] }
        if isVacation { return [allDay("Vacation", in: .vacation)] }
        return weeksAhead > 0 ? [] : slots.map(event)
    }

    private var weeksAhead: Int {
        let start = Period(.week, containing: today).days.lowerBound
        let own = Period(.week, containing: day).days.lowerBound
        return start.distance(to: own) / Weekday.allCases.count
    }

    private var isHoliday: Bool {
        weeksAhead == Self.holidayWeek && day.weekday == .monday
    }

    private var isVacation: Bool {
        switch weeksAhead {
        case Self.dayOffWeek: day.weekday == .friday
        case Self.vacationWeek: day.weekday.isWorkingDay
        default: false
        }
    }

    private var slots: [Slot] {
        switch day.weekday {
        case .monday: Self.atHome + [Self.study]
        case .friday: Self.atHome + [Self.choir]
        case .tuesday, .thursday: Self.onSite + [Self.run]
        case .wednesday: Self.onSite
        case .saturday: [Self.longRun, Self.garden]
        case .sunday: []
        }
    }

    private func allDay(_ title: String, in calendar: InventedCalendar) -> CalendarEvent {
        CalendarEvent(
            calendar: calendar.onDevice.id,
            title: EventTitle(title),
            time: .allDay(day...day),
        )
    }

    private func event(at slot: Slot) -> CalendarEvent {
        let start = clock.start(of: day)
        return CalendarEvent(
            calendar: slot.calendar.onDevice.id,
            title: EventTitle(slot.title),
            time: CalendarEvent.Time(
                from: start + slot.hours.lowerBound * Self.secondsInHour,
                to: start + slot.hours.upperBound * Self.secondsInHour,
            ),
        )
    }
}
