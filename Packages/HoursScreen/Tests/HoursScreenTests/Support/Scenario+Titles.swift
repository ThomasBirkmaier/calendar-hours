import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns what is behind the hours of an other calendar in the period of a length around a
    /// day, by default around today.
    func other(_ calendar: String, in unit: Period.Unit, at day: Day? = nil) -> OtherCalendarPage? {
        let open = Place.Open.other(CalendarID(calendar), unit)
        return if case .calendar(let page) = opened(open, at: day) { page } else { nil }
    }

    /// Returns the titles that stand on the home screen once the person has done some steps, or nil
    /// when none can be open there.
    func titlePage(after steps: [Step]) -> OtherCalendarPage? {
        if case .calendar(let page) = home(after: steps).figures?.opened { page } else { nil }
    }

    /// Returns the rows of these titles: the name, the day where one stands, and the hours.
    func titles(after steps: Step...) -> [[String]] {
        titlePage(after: steps)?.titles.content?.map(\.texts) ?? []
    }

    /// Returns the events below the open title, each with its day.
    func eventsOfTitle(after steps: Step...) -> [[String]] {
        titlePage(after: steps)?.titles.content?.filter(\.isOpen).flatMap(\.events) ?? []
    }
}

extension TitleRow {
    /// The name, the day where one stands, and the hours.
    var texts: [String] { [name, day, hours].compactMap(\.self) }

    /// The day and the times of each event.
    var events: [[String]] {
        days.flatMap { day in day.events.map { ["\(day.weekday) \(day.date)", $0.times] } }
    }
}
