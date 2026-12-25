extension SpokenHome {
    /// Returns why figures are absent and the way that leads to them.
    static func elements(of cause: CauseText) -> [Element] {
        [cause.spoken, cause.detail].compactMap(\.self).map(Element.init) + [Element(cause.button)]
    }

    /// Returns what needs an answer or has gone wrong.
    static func elements(of notices: [Notice]) -> [Element] {
        notices.map { Element($0.words) }
    }

    /// Returns the week with its days, as long as it is open.
    static func elements(of week: WeekPage) -> [Element] {
        let hours = [Element(week.hours), week.difference.content.map { Element($0.spoken) }]
        let days = week.hours.isOpen ? week.days.content ?? [] : []
        return hours.compactMap(\.self) + elements(of: week.onSite)
            + (week.note.map(elements) ?? []) + days.map(Element.init)
    }

    /// Returns what stands below the line of the week.
    private static func elements(of note: WeekPage.Note) -> [Element] {
        switch note {
        case .cause(let cause): elements(of: cause)
        case .daysOff(let lines): lines.prefix(1).flatMap(\.daysOff).map { Element($0.spoken) }
        case .empty(let text): [Element(text)]
        }
    }

    /// Returns the month or the year.
    static func elements(of row: PeriodRow) -> [Element] {
        [Element(row.hours)].compactMap(\.self) + elements(of: row.onSite)
    }

    /// Returns the attendance rate and the days that it is made of, or nothing for somebody who
    /// does not use days on site.
    ///
    /// The rate says how many days the goal still needs, and opens the same days as they do.
    private static func elements(of onSite: OnSiteFigures?) -> [Element] {
        guard let onSite else { return [] }
        return [Element(onSite.rate), onSite.split.flatMap(Element.init)].compactMap(\.self)
    }

    /// Returns a day whose events are on show.
    static func elements(of day: DayPage) -> [Element] {
        let statement = day.dayOff?.spoken ?? day.noEvents?.lowercased()
        return [Element(Wording.sentence(day.name, [statement]))]
            + (day.events.content ?? []).map { Element($0.spoken) }
    }

    /// Returns all other calendars, also those for which a line has no room, each of them with its
    /// events as long as they are open, and then what opens or closes their list.
    static func elements(
        of others: OtherCalendars,
        showing line: OtherCalendars.Line?,
        _ opened: OpenedPage?,
    ) -> [Element] {
        let events: [Element] =
            if case .calendar(let page) = opened { elements(of: page) } else { [] }
        return others.all.flatMap { [Element($0)] + ($0.isOpen ? events : []) }
            + [others.closing ?? line?.rest].compactMap(\.self).map(Element.init)
    }

    /// Returns the events of an other calendar.
    private static func elements(of page: OtherCalendarPage) -> [Element] {
        ((page.days.content ?? []).map(\.spoken) + [page.noEvents].compactMap(\.self))
            .map(Element.init)
    }
}
