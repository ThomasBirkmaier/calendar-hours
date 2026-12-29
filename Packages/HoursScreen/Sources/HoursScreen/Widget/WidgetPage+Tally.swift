public import HoursCore

extension WidgetPage {
    /// What a round widget with several periods shows: one figure for each, below what they mean.
    public struct Tally: Hashable, Sendable {
        /// What the figures mean, such as “on site”.
        public let subject: String
        /// The periods, from the shortest to the longest.
        public let entries: [Entry]
    }
}

extension WidgetPage.Tally {
    /// The figure of a period.
    public struct Entry: Hashable, Sendable, Identifiable {
        /// The length of the period.
        public let id: Period.Unit
        /// The letter that stands for it, such as “M”.
        public let letter: String
        /// The figure or the word in its place, or nil as long as it is on its way.
        public let figure: String?
        /// Whether the figure says nothing yet, such as “0”, so that it steps back.
        public let isFaint: Bool
    }

    /// Creates the figures from the rows of a widget, or nil without one and for a widget that
    /// shows them in another way.
    init?(_ rows: [WidgetPage.Row], in form: WidgetPage.Form, _ facts: Facts, _ formats: Formats) {
        guard form == .roundMonth || form == .roundWeek, let first = rows.first else { return nil }
        subject = first.onSite == nil ? Wording.Widgets.hours : Wording.Widgets.onSite
        entries = rows.map { Entry($0, facts, formats) }
    }
}

extension WidgetPage.Tally.Entry {
    /// Creates the figure of a row: its attendance rate, or its hours for somebody who does not use
    /// days on site.
    init(_ row: WidgetPage.Row, _ facts: Facts, _ formats: Formats) {
        id = row.id
        letter = Wording.Widgets.letter(of: row.id)
        if let percent = row.onSite?.rate.percent {
            figure = percent.text
            isFaint = percent == .nothing
        } else {
            figure = Self.shortHours(row, facts, formats)
            isFaint = row.hours.isZero
        }
    }

    /// Returns the actual hours of a row as a round widget has room for them, or what stands in
    /// their place.
    private static func shortHours(
        _ row: WidgetPage.Row,
        _ facts: Facts,
        _ formats: Formats,
    ) -> String? {
        guard let hours = facts.summary(of: row.name.period).content?.actual,
            hours >= .hours(Design.RoundWidget.leastWholeHours)
        else { return row.hours.text }
        return formats.hours.wholeHours(hours)
    }
}
