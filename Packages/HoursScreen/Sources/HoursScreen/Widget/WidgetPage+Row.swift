import HoursCore

extension WidgetPage {
    /// What a widget shows of a week, a month or a year.
    public struct Row: Hashable, Sendable {
        /// The name, such as “This week”.
        public let name: PeriodName
        /// The actual hours and the target hours.
        public let hours: HoursFigure
        /// The attendance rate, or nil where the widget has no room for it.
        public let rate: RateFigure?

        /// The sentences that VoiceOver speaks.
        var sentences: [String] {
            let rates = [rate].compactMap(\.self).filter(\.percent.hasAnswer)
            return [hours.spoken] + rates.map(\.spoken)
        }

        /// Creates the row of a period.
        init(of period: Period, in form: Form, _ facts: Facts, _ formats: Formats) {
            name = facts.name(of: period, formats)
            hours = HoursFigure(of: name, .nothing, facts, formats, saying: nil)
            rate =
                form.showsRate ? RateFigure(of: name, .nothing, facts, formats, saying: nil) : nil
        }
    }
}
