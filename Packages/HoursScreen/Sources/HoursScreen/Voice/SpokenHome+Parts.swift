extension SpokenHome {
    /// Returns why figures are absent and the way that leads to them.
    static func elements(of cause: CauseText) -> [Element] {
        [cause.title, cause.detail].compactMap(\.self).map(Element.init) + [Element(cause.button)]
    }

    /// Returns what needs an answer or has gone wrong.
    static func elements(of notice: Notice) -> [Element] {
        [Element(notice.text)] + [notice.button].compactMap(\.self).map(Element.init)
    }

    /// Returns what stands below the line of the week.
    static func elements(of note: WeekPage.Note) -> [Element] {
        switch note {
        case .cause(let cause): elements(of: cause)
        case .daysOff(let days): days.map { Element($0.spoken) }
        case .empty(let text): [Element(text)]
        }
    }

    /// Returns what an open figure is made of.
    static func elements(of breakdown: Breakdown) -> [Element] {
        switch breakdown {
        case .days(let days): (days.content ?? []).map { Element($0.spoken, $0.step) }
        case .parts(let parts): (parts.content ?? []).map { Element($0.spoken, $0.step) }
        case .attendance(let page):
            (page.months.content ?? []).map { Element($0.spoken, $0.step) }
                + (page.days.content ?? []).map { Element($0.spoken, $0.step) }
        case .calendar(let page):
            (page.days.content ?? []).map { Element($0.spoken) }
                + [page.noEvents].compactMap(\.self).map(Element.init)
        }
    }

    /// Returns a day whose events are on show.
    static func elements(of day: DayPage) -> [Element] {
        let statement = day.dayOff?.spoken ?? day.noEvents?.lowercased()
        return [Element(Wording.sentence(day.name, [statement]))]
            + (day.events.content ?? []).map { Element($0.spoken) }
    }

    /// Returns all other calendars, also those for which a line has no room.
    static func elements(of others: OtherCalendars) -> [Element] {
        others.all.map { Element($0.spoken, $0.step) }
            + [others.closing].compactMap(\.self).map(Element.init)
    }
}
