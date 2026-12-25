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
        /// Where the target hours up to today end on this line, or nil without any.
        public let upToToday: Double?
        /// The attendance rate with the goal of a month, or nil where the widget has no room for it
        /// and for somebody who does not use days on site.
        public let onSite: OnSiteFigures?

        /// The name with the hours, such as “This week 37.5 / 36”.
        var text: String {
            [name.title, hours.text, hours.behindActual].compactMap(\.self)
                .joined(separator: " ")
        }

        /// The sentences that VoiceOver speaks.
        var sentences: [String] {
            let rates = [onSite?.rate].compactMap(\.self).filter(\.percent.hasAnswer)
            return [hours.spoken] + rates.map(\.spoken)
        }
    }
}

extension WidgetPage.Row {
    /// Creates the row of a week.
    init(ofWeek period: Period, in form: WidgetPage.Form, _ facts: Facts, _ formats: Formats) {
        id = period.unit
        name = facts.name(of: period, formats)
        hours = HoursFigure(of: name, .nothing, facts, formats, saying: nil)
        week = WeekLine(of: period, facts)
        line = nil
        upToToday = nil
        onSite = form.showsRate ? OnSiteFigures(of: name, .nothing, facts, formats) : nil
    }

    /// Creates the row of a month or a year, which shows the same as in the app.
    init(_ row: PeriodRow) {
        id = row.name.period.unit
        name = row.name
        hours = row.hours
        week = nil
        line = row.line
        upToToday = row.upToToday?.place
        onSite = row.onSite
    }
}
