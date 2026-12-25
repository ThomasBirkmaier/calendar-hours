import HoursScreen

/// What a bar of a widget shows, in parts of its width.
struct Lane: Equatable {
    /// A rail over the whole width, without anything on it.
    static let empty = Self(filled: 0, rail: 1, target: nil, today: nil)

    /// How far the bar goes.
    let filled: Double
    /// How far the rail goes on behind it.
    let rail: Double
    /// Where the target or the goal stands, or nil when there is none.
    let target: Double?
    /// Where the target stands today, or nil when nobody asks.
    let today: Double?
}

extension Lane {
    /// Creates the hours of a week as one bar.
    init(_ week: WeekLine) {
        self.init(filled: week.filled, rail: week.target ?? 0, target: week.target, today: nil)
    }

    /// Creates the hours of a month or a year, with what the target is today.
    init(_ hours: HoursLine, today: Double?) {
        self.init(
            filled: hours.filled,
            rail: hours.target ?? HoursBar.rail,
            target: hours.target,
            today: today,
        )
    }

    /// Creates the days on site of a period.
    init(_ onSite: OnSiteFigures) {
        self.init(filled: onSite.rate.part, rail: 1, target: onSite.goal, today: nil)
    }
}
