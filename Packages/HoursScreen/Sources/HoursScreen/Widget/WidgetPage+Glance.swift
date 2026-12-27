import HoursCore

extension WidgetPage {
    /// What a small or a round widget shows of its period: one figure with a line and a few words.
    public struct Glance: Hashable, Sendable {
        /// The name of the period, such as “October”.
        public let name: String
        /// What stands behind the name, such as “on site”, or nil.
        public let subject: String?
        /// The figure or the word in its place, or nil as long as it is on its way.
        public let figure: String?
        /// Whether the figure says nothing yet, such as “0”, so that it steps back.
        public let isFaint: Bool
        /// What stands behind the figure, such as “/ 36”, or nil.
        public let unit: String?
        /// The line, or nil for a week that is off as a whole and for a month while a cause leaves
        /// its target open.
        public let line: Line?
        /// The last words of the small widget, such as “1 more day”, or nil without any and while a
        /// cause or the age of the figures stands in their place.
        public let foot: String?
        /// The word at the foot of the round widget, such as “/ 36”, or nil.
        public let label: String?
    }
}

extension WidgetPage.Glance {
    /// The line below the figure.
    public enum Line: Hashable, Sendable {
        /// The days of a week.
        case week(WeekLine)
        /// The hours of a month.
        case hours(HoursLine)
        /// The days on site of a month, with its goal.
        case onSite(OnSiteFigures)
    }

    /// Creates the figure of a widget from its first row, or nil without one and for the medium
    /// and the large widget, which have several.
    init?(
        _ row: WidgetPage.Row?,
        in form: WidgetPage.Form,
        showsAge: Bool,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        guard let row else { return nil }
        switch form {
        case .small, .lockScreen:
            self.init(ofWeek: row)
        case .medium, .large:
            return nil
        case .month, .roundMonth:
            if let onSite = row.onSite {
                self.init(row, onSite, showsAge: showsAge)
            } else {
                let hours = form == .month ? row.hours.text : Self.shortHours(row, facts, formats)
                self.init(ofMonth: row, hours, showsAge: showsAge, facts)
            }
        }
    }

    private init(ofWeek row: WidgetPage.Row) {
        name = row.name.title
        subject = nil
        figure = row.hours.text
        isFaint = row.hours.isZero
        unit = row.hours.behindActual
        line = row.week.map(Line.week)
        foot = nil
        label = row.hours.behindActual
    }

    private init(_ row: WidgetPage.Row, _ onSite: OnSiteFigures, showsAge: Bool) {
        name = row.name.title
        subject = Wording.Widgets.onSite
        figure = onSite.rate.percent.text
        isFaint = onSite.rate.percent == .nothing
        unit = nil
        line = .onSite(onSite)
        foot = showsAge ? nil : onSite.remaining?.text
        label = Wording.Widgets.onSite
    }

    /// Creates the hours of a month.
    ///
    /// The target hours stand at the foot, because the number of a month is too long to have them
    /// behind it. Only where a cause takes this place they stand there, and the large figure gets
    /// smaller for them.
    private init(
        ofMonth row: WidgetPage.Row,
        _ hours: String?,
        showsAge: Bool,
        _ facts: Facts,
    ) {
        let hasFoot = facts.cause == nil && !showsAge
        name = row.name.title
        subject = nil
        figure = hours
        isFaint = row.hours.isZero
        unit = row.hours.behindActual.map { facts.cause == nil ? Wording.Hours.unit : $0 }
        line = row.line.map(Line.hours)
        foot = hasFoot ? row.hours.target.content.map(Wording.Widgets.target) : nil
        label = row.name.period.days.lowerBound.month.shortName
    }

    /// Returns the actual hours of a row as the round widget has room for them, or what stands in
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
