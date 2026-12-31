import HoursCore

extension WidgetPage {
    /// What stands on the glass of the large widget besides the days of its week.
    ///
    /// It is what the app says of the same week when it is open.
    public struct Glass: Hashable, Sendable {
        /// The name of the week, such as “This week” or “Week 41”.
        public let name: PeriodName
        /// What stands behind the name: the dates, such as “12 – 18 Oct”, or how old the figures
        /// are.
        public let subtitle: String
        /// The actual hours, the target hours and the time with the commute.
        public let hours: HoursFigure
        /// The actual hours minus the target hours, such as “+1.5”, or nil without any.
        public let difference: String?
        /// What stands above the attendance rate, or nil for somebody who does not use days on site
        /// and while a cause withholds the rate.
        public let rateTitle: String?
        /// What stands behind the attendance rate in the widget of seven weeks, which has no title
        /// above it, or nil as well.
        public var rateUnit: String? { rateTitle.map { _ in Wording.Widgets.onSite } }
        /// The attendance rate, or nil for somebody who does not use days on site.
        public let onSite: OnSiteFigures?
        /// Why days are off, in ever fewer words, or nothing without a day off.
        public let reasons: [String]
        /// What stands for a week without any event, such as “Nothing recorded”, or nil.
        ///
        /// VoiceOver does not speak it, because it says that the hours are 0.
        public let nothing: String?
        /// The sentences that VoiceOver speaks.
        let sentences: [String]
    }
}

extension WidgetPage.Glass {
    /// Creates what stands on the glass.
    ///
    /// - Parameters:
    ///   - week: The week that is read.
    ///   - line: Its days with their hours, or nil without any.
    ///   - age: How old the figures are, or nil.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers and dates.
    init(
        of week: Period,
        line: WeekLine?,
        age: SpokenText?,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let page = WeekPage(of: week.days.lowerBound, noteOf: week, .glass, facts, formats)
        let daysOff = WeekPage.DaysOffLine.all(in: week, facts, formats)
        name = page.name
        subtitle = age?.text ?? formats.dates.dates(week.days)
        hours = page.hours
        difference = page.difference.content?.text
        rateTitle = page.rateTitle
        onSite = page.onSite
        reasons = daysOff.map(\.text)
        nothing = if case .empty(let words) = page.note { words } else { nil }
        let figures =
            WidgetPage.Row.sentences(page.hours, page.onSite)
            + [page.difference.content?.spoken].compactMap(\.self)
        sentences =
            [Wording.sentence(page.name.spoken, joining: figures)]
            + [Wording.joined(line?.blocks.map(\.spoken) ?? [])].filter { !$0.isEmpty }
            + (daysOff.first?.daysOff.map(\.spoken) ?? [])
    }
}
