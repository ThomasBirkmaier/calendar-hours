import HoursScreen

/// What stands in a place of the list of all calendars.
struct CalendarCell: Identifiable, Equatable {
    /// What a place shows.
    enum Content: Equatable {
        /// A calendar with its hours.
        case calendar(OtherCalendarFigure)
        /// How many calendars have no place yet, such as “+3”. It leads to them.
        case more(String)
    }

    /// The place in the order in which one reads them, from 0 on.
    let id: Int
    /// What stands there.
    let content: Content

    /// Returns what stands in the places of the list.
    ///
    /// - Parameters:
    ///   - others: All calendars.
    ///   - first: How many of them have been on the pages before this one.
    ///   - places: How many places there are.
    /// - Returns: The calendars of this page. When there are more, the last place counts them.
    static func page(of others: OtherCalendars, after first: Int, in places: Int) -> [Self] {
        let left = others.all.dropFirst(first)
        let isWhole = left.count <= places
        let shown = isWhole ? left : left.prefix(max(places - 1, 0))
        let calendars = shown.map(Content.calendar)
        // The line with as many calendars as have been shown says how many it leaves out.
        let rest = others.lines.first { $0.figures.count == first + shown.count }?.rest
        let more = isWhole ? [] : [rest.map { Content.more($0.text) }].compactMap(\.self)
        return (calendars + more).enumerated().map { Self(id: $0, content: $1) }
    }
}
