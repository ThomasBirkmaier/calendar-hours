/// What VoiceOver comes to among the figures of the home screen, one element after the other.
///
/// Each figure is spoken with what it means. A cause is spoken once and not for every figure that
/// it withholds, and nothing is said about what is on its way. The strip is an element of its own,
/// `StripValue`. The sentences of the settings and the rules stand on the screen as texts and
/// buttons, so they need no list.
public struct SpokenHome: Hashable, Sendable {
    /// The elements in their order.
    public let elements: [Element]

    /// Creates the elements of the home screen.
    public init(_ page: HomePage) {
        elements =
            switch page {
            case .noAccess(let cause): Self.elements(of: cause)
            case .figures(let figures): Self.elements(of: figures)
            }
    }

    /// Returns the elements from the top to the bottom of the screen.
    private static func elements(of page: HomeFigures) -> [Element] {
        let open: Breakdown? = if case .breakdown(let open) = page.opened { open } else { nil }
        let above = [
            page.notices.flatMap(elements), elements(of: page.week, beside: open),
            elements(of: page.month, beside: open), elements(of: page.year, beside: open),
        ]
        let below = [
            open.map(elements), page.shownDay.map(elements), page.others.map(elements),
            [page.today?.button, page.rules, page.settings].compactMap(\.self).map(Element.init),
        ]
        return (above + below.compactMap(\.self)).flatMap(\.self)
    }

    /// Returns the elements of the week.
    private static func elements(of week: WeekPage, beside open: Breakdown?) -> [Element] {
        let isOpen = if case .days = open { true } else { false }
        let figures = [
            Element(week.hours),
            isOpen ? week.difference.content.map { Element($0.spoken) } : nil,
            Element(week.share), Element(week.split, beside: open),
        ]
        // Opened days say themselves why they are off.
        if isOpen, case .daysOff = week.note { return figures.compactMap(\.self) }
        return figures.compactMap(\.self) + (week.note.map(elements) ?? [])
    }

    /// Returns the elements of the month or the year.
    private static func elements(of row: PeriodRow, beside open: Breakdown?) -> [Element] {
        let figures = [
            Element(row.hours), Element(row.share), Element(row.split, beside: open),
            row.remaining.map { Element($0.spoken, $0.step) },
        ]
        return figures.compactMap(\.self)
    }
}
