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

        /// The name with the hours, such as “This week 37.5 / 36”.
        var text: String {
            [name.title, hours.text, hours.behindActual].compactMap(\.self)
                .joined(separator: " ")
        }

        /// What VoiceOver speaks where the row is an element of its own.
        public var spoken: String { Wording.sentence(name.spoken, joining: sentences) }

        /// The sentences that VoiceOver speaks.
        let sentences: [String]
    }
}
