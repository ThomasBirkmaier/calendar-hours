import HoursScreen

extension Tap {
    /// Whether it opens or closes an other calendar, the titles of work or the list of calendars.
    var isOfOthers: Bool {
        if case .step(.tap(let open)) = self { open.isOfOthers } else { false }
    }

    /// Whether it opens or closes the events of a day.
    var isOfDay: Bool { if case .step(.day) = self { true } else { false } }

    /// Whether it opens or closes the events of an other calendar.
    var isOfCalendar: Bool {
        if case .step(.tap(.other)) = self { true } else { false }
    }
}
