import HoursCore

extension CalendarDescription {
    /// The title of the calendar, or what stands for a calendar without one.
    var name: String {
        title.allSatisfy(\.isWhitespace) ? Wording.Calendars.noName : title
    }
}

extension Sequence<CalendarDescription> {
    /// The names of the calendars, each one once and in the order of the alphabet.
    var names: [String] { Set(map(\.name)).sorted() }

    /// The names that more than one of the calendars has.
    var sharedNames: Set<String> {
        Set(Dictionary(grouping: map(\.name)) { $0 }.filter { $0.value.count > 1 }.keys)
    }
}
