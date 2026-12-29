/// What VoiceOver comes to among the figures of the home screen, one element after the other.
///
/// Each figure is spoken with what it means. A cause is spoken once and not for every figure that
/// it withholds, and nothing is said about what is on its way. The strip is an element of its own,
/// `StripValue`. The sentences of the settings and the rules stand on the screen as texts and
/// buttons, so they need no list.
public struct SpokenHome: Hashable, Sendable {
    /// The figures and all that belongs to them, or why there are none.
    public let figures: [Element]
    /// The buttons at the foot of the screen and the notices between them, which come last.
    ///
    /// Without calendar access the links below the reason stand in the place of the buttons.
    public let foot: [Element]

    /// All elements in their order.
    public var elements: [Element] { figures + foot }

    /// Creates the elements of the home screen.
    ///
    /// - Parameters:
    ///   - page: What the home screen says.
    ///   - line: The line of the other calendars that has room, or nil while none is seen. What it
    ///     leaves out leads to the list of all, or in a wide window to the next ones.
    ///   - hasWork: Whether the word for the work has room in front of this line.
    public init(
        _ page: HomePage,
        showing line: OtherCalendars.Line? = nil,
        hasWork: Bool = true,
    ) {
        switch page {
        case .noAccess(let page):
            figures = Self.elements(of: page.cause)
            foot = page.links.map(Element.init) + Self.elements(of: page.notices)
        case .figures(let page):
            figures = Self.elements(of: page, showing: line, hasWork: hasWork)
            foot = Self.buttons(of: page)
        }
    }

    /// Returns the elements above the buttons, from the top to the bottom.
    ///
    /// What is open above the strip follows the figure that it belongs to, and the events of a day
    /// follow all days of the week, which belong together. What is open on the strip comes last.
    private static func elements(
        of page: HomeFigures,
        showing line: OtherCalendars.Line?,
        hasWork: Bool,
    ) -> [Element] {
        let parts = [
            elements(of: page.week, page.dayKey), page.shownDay.map(elements) ?? [],
            elements(of: page.month, page.dayKey), elements(of: page.year, page.dayKey),
            page.dayKey.flatMap(Element.init).map { [$0] } ?? [],
            page.others.map { elements(of: $0, showing: line, hasWork: hasWork, page.opened) }
                ?? [],
        ]
        return parts.flatMap(\.self) + days(behind: page.opened)
            + (page.parts?.content ?? []).map(Element.init)
    }

    /// Returns the days behind an open attendance rate.
    private static func days(behind opened: OpenedPage?) -> [Element] {
        guard case .attendance(let page) = opened else { return [] }
        return (page.days.content ?? []).map(Element.init)
    }

    /// Returns the buttons at the end, which in a window are those of its toolbar, with the notices
    /// between them.
    ///
    /// The rules come before the settings at the foot of a screen, and behind them in a toolbar.
    private static func buttons(of page: HomeFigures) -> [Element] {
        let rules = Element(page.rules.spoken, .rules, isOpen: page.shownRules != nil)
        let settings = Element(page.settings)
        return [page.today?.button].compactMap(\.self).map(Element.init)
            + elements(of: page.notices)
            + (page.hasTitleBar ? [settings, rules] : [rules, settings])
    }
}
