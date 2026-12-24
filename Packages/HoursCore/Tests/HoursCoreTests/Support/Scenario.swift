import Foundation
import HoursCore
import Testing

/// Calendars with invented events, evaluated in the time zone of the test run.
struct Scenario {
    static let work = CalendarID("work")
    static let vacation = CalendarID("vacation")
    static let holidays = CalendarID("holidays")
    static let training = CalendarID("training")
    static let household = CalendarID("household")

    private static let secondsInMinute = 60.0

    let clock = DayClock(timeZone: .current)
    var events: [CalendarEvent] = []
    var settings = SettingsDocument()

    /// What the user has set, for a device that has all calendars.
    var rules: EvaluationRules {
        let calendars = [Self.work, Self.vacation, Self.holidays]
            .map { calendar in
                DeviceCalendar(id: calendar, description: Self.description(of: calendar))
            }
        return EvaluationRules(settings, calendars: .init(settings, calendars: calendars))
    }

    init() {
        settings.assign(.work, to: Self.description(of: Self.work), at: .now)
        settings.assign(.vacation, to: Self.description(of: Self.vacation), at: .now)
        settings.assign(.holidays, to: Self.description(of: Self.holidays), at: .now)
    }

    private static func description(of calendar: CalendarID) -> CalendarDescription {
        CalendarDescription(title: calendar.rawValue, account: "Cloud")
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

    /// Returns the figures that the view of the period with the day shows.
    func shows(_ unit: Period.Unit, of day: Day) throws -> ReportText {
        let period = Period(unit, containing: day)
        let summary = try #require(evaluation(of: period.days).summary(of: period))
        return ReportText(summary, format: .english)
    }

    /// Evaluates a range of days.
    func evaluation(of days: ClosedRange<Day>) -> Evaluation {
        Evaluation(of: days, events: events, rules: rules, clock: clock)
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
