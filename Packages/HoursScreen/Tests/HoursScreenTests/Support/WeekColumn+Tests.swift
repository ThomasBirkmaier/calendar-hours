import HoursCore

@testable import HoursScreen

extension DayKind {
    /// A day with a commute.
    static let onSite = Self.recorded(.onSite)
    /// A day with work and without a commute.
    static let home = Self.recorded(.atHome)
    /// A day off.
    static let off = Self.recorded(.dayOff)
}

extension WeekColumn.Entry {
    /// Creates a day of which everything is known.
    static func certain(_ weekday: Weekday, _ hours: Double, _ kind: DayKind?) -> Self {
        Self(
            weekday: weekday,
            hours: hours,
            kind: kind,
            countsDaysOnSite: true,
            isOff: kind == .off,
            isCertain: true,
        )
    }
}

extension WeekColumn {
    /// Makes up a week of days at home, on site, off or still open, some with a weekend.
    static func invented(_ seed: Int) -> Self {
        var dice = Dice(seed + 3)
        let kinds: [DayKind] = [.onSite, .home, .off, .open]
        let days = Weekday.allCases.map { weekday -> Entry in
            let kind = weekday.isWorkingDay ? kinds.randomElement(using: &dice) : nil
            let works =
                kind == .onSite || kind == .home || Int.random(in: 0..<4, using: &dice) == 0
            let hours = works && kind != .open ? Double.random(in: 0.5...11, using: &dice) : 0
            return .certain(weekday, hours, kind)
        }
        return Self(target: 36, days: days)
    }

    /// Creates a week from the hours and the kinds of its days, from Monday on.
    static func of(_ days: [(Double, DayKind?)], target: Double? = 36) -> Self {
        let entries = zip(Weekday.allCases, days)
            .map { Entry.certain($0, $1.0, $1.1) }
        return Self(target: target, days: entries)
    }
}
