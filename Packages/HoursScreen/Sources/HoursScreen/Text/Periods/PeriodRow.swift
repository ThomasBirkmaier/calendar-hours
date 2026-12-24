import HoursCore

/// What the home screen says about a month or a year.
public struct PeriodRow: Hashable, Sendable {
    private static let percentOfAll = 100.0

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
    /// The attendance rate.
    public let share: ShareFigure
    /// The days that the rate is made of, which stand beside it as long as a rate is open.
    public let split: ShareSplit
    /// Where the goal stands on the line of the attendance rate of a month, from 0 to 1, or nil
    /// without a goal.
    public let goal: Double?
    /// The days that a month still needs to reach the goal, or nil when it needs none.
    public let remaining: RemainingDays?

    /// Creates the row of a month or a year.
    init(of period: Period, _ facts: Facts, _ formats: Formats) {
        name = PeriodName(period, today: facts.moment.today, format: formats.dates)
        line = HoursLine(of: period, facts)
        upToToday = UpToToday(in: period, facts, formats)
        hours = HoursFigure(of: period, name, facts, formats).saying(upToToday?.statement)
        let isMonth = period.unit == .month
        goal = isMonth ? Self.goal(facts) : nil
        remaining =
            isMonth ? RemainingDays(in: period.days.lowerBound.month, name, facts, formats) : nil
        split = ShareSplit(of: period, name, facts, formats)
        share = ShareFigure(of: period, name, facts, formats).saying(remaining?.statement)
    }

    /// Returns the goal as a part of 1, or nil without one or while a cause withholds the rates.
    private static func goal(_ facts: Facts) -> Double? {
        guard facts.cause == nil else { return nil }
        return facts.reading.content?.goal.map { Double($0.percent) / percentOfAll }
    }
}
