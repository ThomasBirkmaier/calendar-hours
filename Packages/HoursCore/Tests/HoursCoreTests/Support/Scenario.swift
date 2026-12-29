import Foundation
import HoursCore
import Testing

/// Calendars with invented events, evaluated in the time zone of the test run.
struct Scenario {
    static let work = CalendarID("work")
    static let vacation = CalendarID("vacation")
    static let holidays = CalendarID("holidays")
    static let commute = CalendarID("commute")
    /// Further calendars for the roles of the first ones.
    static let secondWork = CalendarID("work 2")
    static let secondCommute = CalendarID("commute 2")
    static let training = CalendarID("training")
    static let household = CalendarID("household")
    static let garden = CalendarID("garden")

    private static let secondsInMinute = 60.0

    var clock = DayClock(timeZone: .current)
    /// The calendars of the device about which the settings can say something.
    var calendars = [work, vacation, holidays, commute]
    var events: [CalendarEvent] = []
    var settings = SettingsDocument()

    /// The calendars of the device that the settings give a role.
    var assignment: CalendarAssignment {
        let found = calendars.map { calendar in
            DeviceCalendar(id: calendar, description: Self.description(of: calendar))
        }
        return CalendarAssignment(settings, calendars: found)
    }

    /// What the user has set, for the calendars of the device.
    var rules: EvaluationRules {
        EvaluationRules(settings, calendars: assignment)
    }

    init() {
        assign(.work, to: Self.work)
        assign(.vacation, to: Self.vacation)
        assign(.holidays, to: Self.holidays)
    }

    private static func description(of calendar: CalendarID) -> CalendarDescription {
        CalendarDescription(title: calendar.rawValue, account: "Cloud")
    }

    /// Gives a calendar a role, or takes its role away.
    mutating func assign(_ role: CalendarRole?, to calendar: CalendarID) {
        settings.assign(role, to: Self.description(of: calendar), at: .now)
    }

    /// Adds a calendar with a role to the device.
    mutating func addCalendar(_ calendar: CalendarID, as role: CalendarRole) {
        calendars.append(calendar)
        assign(role, to: calendar)
    }

    /// Leaves a calendar of the device out, or shows it again.
    mutating func leaveOut(_ calendar: CalendarID, isLeftOut: Bool = true) {
        let found = DeviceCalendar(id: calendar, description: Self.description(of: calendar))
        settings.leaveOut(found, isLeftOut, in: assignment, at: .now)
    }

    /// Removes a calendar and its events from the device.
    mutating func removeCalendar(_ calendar: CalendarID) {
        calendars.removeAll { $0 == calendar }
        events.removeAll { $0.calendar == calendar }
    }

    /// Adds a timed event; the times are minutes since the start of the day.
    mutating func add(
        _ title: String,
        on day: Day,
        _ time: Range<Int>,
        in calendar: CalendarID = work,
    ) {
        let start = clock.start(of: day)
        let interval = CalendarEvent.Time(
            from: start + Double(time.lowerBound) * Self.secondsInMinute,
            to: start + Double(time.upperBound) * Self.secondsInMinute,
        )
        events.append(.init(calendar: calendar, title: .init(title), time: interval))
    }

    /// Adds an all-day event.
    mutating func addAllDay(
        _ title: String,
        on days: ClosedRange<Day>,
        in calendar: CalendarID = vacation,
    ) {
        events.append(.init(calendar: calendar, title: .init(title), time: .allDay(days)))
    }

    /// Adds a commute event in the morning of each of the days.
    ///
    /// It counts as one only when its calendar has the role commute.
    mutating func addCommute(on days: some Sequence<Day>) {
        for day in days {
            add("Train", on: day, at(7)..<at(8), in: Self.commute)
        }
    }

    /// Adds a work event of eight hours on each of the days.
    mutating func addWork(on days: some Sequence<Day>) {
        for day in days {
            add("Project", on: day, at(9)..<at(17))
        }
    }

    /// Selects a title for a list, or clears its selection.
    mutating func select(_ title: String, in list: TitleList, isSelected: Bool = true) {
        settings.select(EventTitle(title), in: list, isSelected: isSelected, at: .now)
    }

    /// Sets a weekly target in whole hours.
    mutating func setTarget(_ hours: Int, from month: Month) throws {
        try settings.setTarget(.hours(hours), from: month, at: .now)
    }

    /// Returns what the calendars say about a day.
    func record(of day: Day) throws -> DayRecord {
        try #require(evaluation(of: day...day).record(of: day))
    }

    /// Returns the figures of the period with the day.
    func shows(_ unit: Period.Unit, of day: Day) throws -> ShownFigures {
        let period = Period(unit, containing: day)
        let summary = try #require(evaluation(of: period.days).summary(of: period))
        return ShownFigures(summary)
    }

    /// Evaluates a range of days.
    func evaluation(of days: ClosedRange<Day>) -> Evaluation {
        Evaluation(of: [days], events: events, rules: rules, clock: clock)
    }
}

extension HoursFormat {
    /// The number format of the tests.
    static let english = Self(locale: .init(identifier: "en"))
}

/// Returns the minutes from the start of a day to a time of day.
func at(_ hour: Int, _ minute: Int = 0) -> Int {
    hour * 60 + minute
}
