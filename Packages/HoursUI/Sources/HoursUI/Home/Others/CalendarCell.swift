import HoursScreen

/// What stands in a place of the list of the work and all calendars.
struct CalendarCell: Identifiable, Equatable {
    /// What a place shows.
    enum Content: Equatable {
        /// A calendar or the work with its hours.
        case calendar(OtherCalendarFigure)
        /// How many calendars are on other pages, such as “+3”. It leads to the next page.
        case more(String)
    }
    /// What tells a cell of a page from the others.
    struct Name: Hashable {
        /// The place in the order in which one reads them, from 0 on.
        let place: Int
        /// Whether it leads to the next page.
        ///
        /// Such a cell never takes the place of a calendar at once, because there can be too few
        /// places for a moment while the strip makes room.
        let leadsOn: Bool
    }

    /// Where it stands.
    let id: Name
    /// What stands there.
    let content: Content

    /// Whose titles it opens, or nil when it leads to the next page.
    var source: TitleSource? {
        if case .calendar(let figure) = content { figure.id } else { nil }
    }

    /// What a tap asks for, or nil when it only turns the page.
    var tap: Tap? { if case .calendar(let figure) = content { .step(figure.step) } else { nil } }

    /// Returns what stands on a page of the list.
    ///
    /// Behind the last page the first one comes again.
    ///
    /// - Parameters:
    ///   - number: How many pages have been turned.
    ///   - others: All calendars.
    ///   - places: How many places there are.
    /// - Returns: The work and the calendars of the page. When there are more, the last place
    ///   counts them.
    static func page(_ number: Int, of others: OtherCalendars, in places: Int) -> [Self] {
        let listed = others.listed
        let isWhole = listed.count <= places
        let most = max(isWhole ? places : places - 1, 1)
        // The open list can have nothing in a year without any, and then its page is empty.
        let pages = max(listed.count - 1, 0) / most + 1
        let shown = listed.dropFirst(number % pages * most).prefix(most)
        let calendars = shown.enumerated()
            .map { Self(id: Name(place: $0, leadsOn: false), content: .calendar($1)) }
        guard !isWhole, let rest = others.rest(ofPageWith: shown.count) else { return calendars }
        let way = Self(id: Name(place: places - 1, leadsOn: true), content: .more(rest))
        return calendars + [way]
    }
}
