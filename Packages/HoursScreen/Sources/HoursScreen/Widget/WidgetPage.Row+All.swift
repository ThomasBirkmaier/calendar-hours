import HoursCore

extension WidgetPage.Row {
    /// Creates the row of a week.
    ///
    /// In two weeks the same hours are equally long. Only where the line has taken the width of the
    /// rates its target stands above those of the month and of the year, as in the app.
    private init(ofWeek period: Period, _ facts: Facts, _ formats: Formats, showsRate: Bool) {
        let name = facts.name(of: period, formats)
        let hours = HoursFigure(of: name, .nothing, facts, formats, saying: nil)
        let figures = showsRate ? OnSiteFigures(of: name, .nothing, facts, formats) : nil
        id = period.unit
        self.name = name
        self.hours = hours
        let isWide = showsRate && !facts.countsDaysOnSite
        let room = isWide ? facts.wholeLine(of: period) : nil
        week = WeekLine(of: period, room: room ?? WeekLine.usualRoom, facts, formats)
        line = nil
        upToToday = nil
        onSite = figures
        sentences = Self.sentences(hours, figures)
    }

    /// Creates the row of a month or a year, which shows the same as in the app.
    private init(_ row: PeriodRow) {
        id = row.name.period.unit
        name = row.name
        hours = row.hours
        week = nil
        line = row.line
        upToToday = row.upToToday?.place
        onSite = row.onSite
        sentences = Self.sentences(row.hours, row.onSite)
    }

    /// Creates the row of the month in a widget of its own, which tells of one thing: of days on
    /// site or of the hours.
    ///
    /// While a cause withholds the attendance rate, the hours take its place. The round widget has
    /// no room for both and only says the cause, so it has no row then.
    private init?(
        ofMonth period: Period,
        in form: WidgetPage.Form,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let isWhole = facts.cause == nil
        guard isWhole || !facts.countsDaysOnSite || form == .month else { return nil }
        let name = facts.name(of: period, formats)
        let hours = HoursFigure(of: name, .nothing, facts, formats, saying: nil)
        let figures = isWhole ? OnSiteFigures(of: name, .nothing, facts, formats) : nil
        id = period.unit
        self.name = name
        self.hours = hours
        week = nil
        line = HoursLine(of: period, facts)
        upToToday = nil
        onSite = figures
        sentences = [figures?.rate.spoken ?? hours.spoken]
    }

    /// Returns the rows that a widget has room for around a day.
    static func all(
        in form: WidgetPage.Form,
        around day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) -> [Self] {
        let week = Period(.week, containing: day)
        let month = Period(.month, containing: day)
        return switch form {
        case .small, .lockScreen: [Self(ofWeek: week, facts, formats, showsRate: false)]
        case .medium:
            [Self(ofWeek: week, facts, formats, showsRate: true)]
                + all(in: .large, around: day, facts, formats)
        case .large:
            [month, Period(.year, containing: day)]
                .map { Self(PeriodRow(of: $0, .nothing, facts, formats)) }
        case .month, .roundMonth:
            [Self(ofMonth: month, in: form, facts, formats)].compactMap(\.self)
        }
    }

    /// Returns what VoiceOver speaks of the hours and the days on site of a period.
    static func sentences(_ hours: HoursFigure, _ onSite: OnSiteFigures?) -> [String] {
        let rates = [onSite?.rate].compactMap(\.self).filter(\.percent.hasAnswer)
        return [hours.spoken] + rates.map(\.spoken)
    }
}
