extension SpokenHome {
    /// Returns why figures are absent and the way that leads to them.
    static func elements(of cause: CauseText) -> [Element] {
        [cause.spoken, cause.detail].compactMap(\.self).map(Element.init) + [Element(cause.button)]
    }

    /// Returns what needs an answer or has gone wrong.
    static func elements(of notices: [Notice]) -> [Element] {
        notices.map { Element($0.words) }
    }

    /// Returns the week with its days, as long as these are on show.
    ///
    /// - Parameters:
    ///   - week: The week.
    ///   - key: What says the days of a rate in place of each rate itself, or nil.
    /// - Returns: The elements, the figures before the days.
    static func elements(of week: WeekPage, _ key: DayKey?) -> [Element] {
        let hours = [Element(week.hours), week.difference.content.map { Element($0.spoken) }]
        let days = week.showsDays ? week.days.content ?? [] : []
        let rows = days.flatMap { day in
            let read = week.event.flatMap { $0.day == day.id ? Element($0.spoken) : nil }
            return [week.daysStand ? Element(standing: day) : Element(day)]
                + [read].compactMap(\.self)
        }
        return hours.compactMap(\.self) + elements(of: week.onSite, key)
            + (week.note.map(elements) ?? []) + rows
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
    static func elements(of row: PeriodRow, _ key: DayKey?) -> [Element] {
        [Element(row.hours)].compactMap(\.self) + elements(of: row.onSite, key)
    }

    /// Returns the attendance rate and the days that it is made of, or nothing for somebody who
    /// does not use days on site.
    ///
    /// The rate says how many days the goal still needs, and opens the same days as they do.
    private static func elements(of onSite: OnSiteFigures?, _ key: DayKey?) -> [Element] {
        guard let onSite else { return [] }
        let split = key == nil ? onSite.split.flatMap(Element.init) : nil
        return [Element(onSite.rate), split].compactMap(\.self)
    }

    /// Returns a day whose events are on show.
    static func elements(of day: DayPage) -> [Element] {
        let statement = day.dayOff?.spoken ?? day.noEvents?.lowercased()
        return [Element(Wording.sentence(day.name, [statement]))]
            + (day.events.content ?? []).map { Element($0.spoken) }
    }

    /// Returns the other calendars.
    ///
    /// - Parameters:
    ///   - others: The other calendars.
    ///   - line: The line of them that has room, or nil while none is seen.
    ///   - opened: What the person has opened.
    /// - Returns: The line as a single button, with the titles behind it that are open. In the open
    ///   list it is the work and each calendar. What closes both comes last. Where the person turns
    ///   the pages of the calendars, it is each one of the page and what leads to the next ones.
    static func elements(
        of others: OtherCalendars,
        showing line: OtherCalendars.Line?,
        _ opened: OpenedPage?,
    ) -> [Element] {
        guard let step = others.step else {
            return (line?.figures ?? others.all).map(Element.init)
                + [line?.rest].compactMap(\.self).map(Element.init)
        }
        let closing = [others.closing].compactMap(\.self).map(Element.init)
        guard !others.isListed else { return others.listed.map(Element.init) + closing }
        let titles: [Element] =
            if case .calendar(let page) = opened { elements(of: page) } else { [] }
        let isOpen = others.opened != nil
        return [Element(others.spoken(showing: line), step, isOpen: isOpen)] + titles + closing
    }

    /// Returns the titles of an other calendar or of the work, the open one with its days.
    private static func elements(of page: OtherCalendarPage) -> [Element] {
        let titles = (page.titles.content ?? [])
            .flatMap { title in
                [Element(title)] + (title.isOpen ? title.days : []).map { Element($0.spoken) }
            }
        return titles + [page.noEvents].compactMap(\.self).map(Element.init)
    }
}
