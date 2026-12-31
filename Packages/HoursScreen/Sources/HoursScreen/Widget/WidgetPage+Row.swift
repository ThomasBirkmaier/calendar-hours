public import HoursCore

extension WidgetPage {
    /// What a widget shows of a week, a month or a year.
    public struct Row: Hashable, Sendable, Identifiable {
        /// The length of the period, of which each widget shows one at most.
        public let id: Period.Unit
        /// The name, such as “This week”.
        public let name: PeriodName
        /// The actual hours and the target hours.
        public let hours: HoursFigure
        /// The days below the hours of a week, or nil for a month or a year, for a week that is off
        /// as a whole and as long as nobody knows them.
        public let week: WeekLine?
        /// The line below the hours of a month or a year, or nil for a week and while a cause
        /// withholds the target hours.
        public let line: HoursLine?
        /// Where the target hours up to today end on this line, or nil without any and in a widget
        /// of the month alone.
        public let upToToday: Double?
        /// The attendance rate with the goal of a month, or nil where the widget has no room for it
        /// and for somebody who does not use days on site.
        public let onSite: OnSiteFigures?

        /// What stands before the attendance rate in a line of its own, or nil without one.
        public var rateTitle: String? { onSite.map { _ in Wording.Rate.title } }

        /// The name with the attendance rate behind it, such as “October · 59% on site”, or the
        /// name alone without a rate.
        public var nameWithRate: String {
            guard let rate = onSite?.rate.percent.content else { return name.title }
            return Wording.Widgets.rate(rate, of: name.title)
        }

        /// What VoiceOver speaks where the row is an element of its own.
        public var spoken: String { Wording.sentence(name.spoken, joining: sentences) }

        /// The sentences that VoiceOver speaks.
        let sentences: [String]
    }
}

extension WidgetPage.Row {
    /// Returns the row in one short text: the name with the hours, such as “This week 37.5 / 36”,
    /// or the hours with the cause that withholds their target.
    func text(beside cause: WidgetPage.Note?) -> String {
        guard let cause else { return words([name.title]) }
        return Wording.Widgets.hours(words([]), beside: cause.short)
    }

    /// Returns the name as well where a cause has taken its place, or nil without a cause.
    func longText(beside cause: WidgetPage.Note?) -> String? {
        cause.map { Wording.Widgets.hours(words([name.title]), beside: $0.short) }
    }

    private func words(_ first: [String]) -> String {
        (first + [hours.text, hours.behindActual].compactMap(\.self)).joined(separator: " ")
    }
}
