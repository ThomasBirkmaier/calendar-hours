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
    ///
    /// - Parameters:
    ///   - page: What the home screen says.
    ///   - line: The line of the other calendars that has room, or nil while none is seen. What it
    ///     leaves out leads to the list of all, or in a wide window to the next ones.
    public init(_ page: HomePage, showing line: OtherCalendars.Line? = nil) {
        elements =
            switch page {
            case .noAccess(let page):
                Self.elements(of: page.cause) + Self.elements(of: page.notices)
            case .figures(let figures): Self.elements(of: figures, showing: line)
            }
    }

    /// Returns the elements from the top to the bottom of the screen.
    ///
    /// What is open follows the figure that it belongs to.
    private static func elements(
        of page: HomeFigures,
        showing line: OtherCalendars.Line?,
    ) -> [Element] {
        let figures = [
            elements(of: page.week, page.dayKey), page.shownDay.map(elements) ?? [],
            elements(of: page.month, page.dayKey), elements(of: page.year, page.dayKey),
            page.dayKey.flatMap(Element.init).map { [$0] } ?? [],
            page.others.map { elements(of: $0, showing: line, page.opened) } ?? [],
        ]
        return figures.flatMap(\.self) + days(behind: page.opened)
            + (page.parts?.content ?? []).map(Element.init) + buttons(of: page)
    }

    /// Returns the days behind an open attendance rate.
    private static func days(behind opened: OpenedPage?) -> [Element] {
        guard case .attendance(let page) = opened else { return [] }
        return (page.days.content ?? []).map(Element.init)
    }

    /// Returns the buttons at the end, which in a window are those of its toolbar.
    private static func buttons(of page: HomeFigures) -> [Element] {
        let rules = Element(page.rules.spoken, .rules, isOpen: page.shownRules != nil)
        return [page.today?.button].compactMap(\.self).map(Element.init)
            + elements(of: page.notices) + [rules]
            + (page.hasTitleBar ? [] : [Element(page.settings)])
    }
}
