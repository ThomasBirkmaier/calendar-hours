import HoursCore

/// What a page says about days on site in a week, a month or a year.
///
/// It is one part of its page, and only for somebody who uses days on site. So without them nothing
/// of it is left, neither a title nor a goal without its rate, and the hours have the room.
public struct OnSiteFigures: Hashable, Sendable {
    private static let percentOfAll = 100.0

    /// What stands above the attendance rate, or nil while a cause withholds the rate.
    public let title: String?
    /// The attendance rate.
    public let rate: RateFigure
    /// The days that the rate is made of, or nil while no rate is open.
    public let split: RateSplit?
    /// Where the goal stands on the line of the attendance rate of a month, from 0 to 1, or nil
    /// without a goal, before the first reading and while a cause withholds the rates.
    public let goal: Double?
    /// The days that a month still needs to reach the goal, or nil when it needs none.
    public let remaining: RemainingDays?

    /// Creates the figures of a period with a name, or nil when the user does not use days on site.
    init?(of name: PeriodName, _ state: OpenState, _ facts: Facts, _ formats: Formats) {
        guard let daysOnSite = facts.daysOnSite else { return nil }
        let monthly = name.period.unit == .month ? daysOnSite.goal : nil
        let needed = monthly.flatMap { RemainingDays(until: $0, in: name, state, facts, formats) }
        rate = RateFigure(of: name, state, facts, formats, saying: needed?.statement)
        title = if case .withheld = rate.percent { nil } else { Wording.Rate.title }
        split = RateSplit(of: name, state, facts, formats)
        let isKnown = facts.reading.content != nil && facts.cause == nil
        goal = isKnown ? monthly.map { Double($0.percent) / Self.percentOfAll } : nil
        remaining = needed
    }
}
