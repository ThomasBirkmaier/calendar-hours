import HoursCore

/// What the home screen says about a month or a year.
public struct PeriodRow: Hashable, Sendable {
    /// The name of the month or the year.
    public let name: PeriodName
    /// The actual hours and the target hours.
    ///
    /// No difference stands beside them, because only a week has one.
    public let hours: HoursFigure
    /// The line below the hours, or nil while a cause withholds the target hours.
    public let line: HoursLine?
    /// The mark of today on the line, or nil in another month or year.
    public let upToToday: UpToToday?
    /// The attendance rate with the goal of a month, or nil for somebody who does not use days on
    /// site.
    public let onSite: OnSiteFigures?

    /// Creates the row of a month or a year.
    init(of period: Period, _ state: OpenState, _ facts: Facts, _ formats: Formats) {
        name = facts.name(of: period, formats)
        line = HoursLine(of: period, facts)
        upToToday = UpToToday(in: period, state, facts, formats)
        hours = HoursFigure(of: name, state, facts, formats, saying: upToToday?.statement)
        onSite = OnSiteFigures(of: name, state, facts, formats)
    }
}
