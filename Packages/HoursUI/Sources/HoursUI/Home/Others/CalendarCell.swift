import HoursCore
import HoursScreen

/// What stands in a place of the list of all calendars.
struct CalendarCell: Identifiable, Equatable {
    /// What a place shows.
    enum Content: Equatable {
        /// A calendar with its hours.
        case calendar(OtherCalendarFigure)
        /// How many calendars are on other pages, such as “+3”. It leads to the next page.
        case more(String)
    }
    /// What tells a cell from what stood in its place before.
    struct Name: Hashable {
        /// The place in the order in which one reads them, from 0 on.
        let place: Int
        /// The calendar, or nil for the way to the next page.
        let calendar: CalendarID?
    }

    /// Where it stands and whose it is.
    let id: Name
    /// What stands there.
    let content: Content

    /// Returns what stands on a page of the list.
    ///
    /// Behind the last page the first one comes again.
    ///
    /// - Parameters:
    ///   - number: How many pages have been turned.
    ///   - others: All calendars.
    ///   - places: How many places there are.
    /// - Returns: The calendars of the page. When there are more, the last place counts them.
    static func page(_ number: Int, of others: OtherCalendars, in places: Int) -> [Self] {
        let isWhole = others.all.count <= places
        let most = max(isWhole ? places : places - 1, 1)
        let pages = (others.all.count - 1) / most + 1
        let shown = others.all.dropFirst(number % pages * most).prefix(most)
        let calendars = shown.enumerated()
            .map { Self(id: Name(place: $0, calendar: $1.id), content: .calendar($1)) }
        // The line with as many calendars as the page says how many it leaves out.
        let line = others.lines.first { $0.figures.count == shown.count }
        guard !isWhole, let rest = line?.rest else { return calendars }
        let way = Self(id: Name(place: places - 1, calendar: nil), content: .more(rest.text))
        return calendars + [way]
    }
}
