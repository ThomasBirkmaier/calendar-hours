import Foundation
import HoursCore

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
    var rules = EvaluationRules()

    init() {
        rules.workCalendars = [Self.work]
        rules.vacationCalendars = [Self.vacation]
        rules.holidayCalendars = [Self.holidays]
    }

    /// Adds a timed event; the times are minutes since the start of the day.
    mutating func add(
        _ title: String,
        on day: Day,
        _ time: Range<Int>,
        in calendar: CalendarID = work,
    ) {
        let start = clock.start(of: day)
        let interval = DateInterval(
            start: start + Double(time.lowerBound) * Self.secondsInMinute,
            end: start + Double(time.upperBound) * Self.secondsInMinute,
        )
        events.append(.init(calendar: calendar, title: .init(title), time: .timed(interval)))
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

    /// Sets a weekly target in whole hours.
    mutating func setTarget(_ hours: Int, from month: Month) throws {
        try rules.targets.set(.hours(hours), from: month)
    }

    /// Returns the figures that the view of the period with the day shows.
    func shows(_ unit: Period.Unit, of day: Day) -> ReportText {
        let evaluation = Evaluation(events, rules: rules, clock: clock)
        let summary = evaluation.summary(of: Period(unit, containing: day).days)
        return ReportText(
            summary,
            unit: unit,
            format: HoursFormat(locale: .init(identifier: "en")),
        )
    }
}

/// Returns the minutes from the start of a day to a time of day.
func at(_ hour: Int, _ minute: Int = 0) -> Int {
    hour * 60 + minute
}
