import HoursCore

/// What the strip shows of one week.
struct WeekColumn: Hashable, Sendable {
    /// One day.
    struct Entry: Hashable {
        let weekday: Weekday
        /// The actual hours as a decimal number.
        let hours: Double
        let look: DayLook
    }

    private static let tenthsInHour = 10.0
    /// More than what a sum of hours can have lost in its last digits, in tenths.
    private static let noise = 0.000001

    /// The target hours as a decimal number, or nil without a target.
    let target: Double?
    /// The days from Monday to Sunday.
    let days: [Entry]
    /// How much of a target is seen, from 0 to 1, because it may come or go.
    var targetPart = 1.0

    /// How much of the target is seen, or 0 without one.
    var seenTarget: Double { target == nil ? 0 : targetPart }

    /// The days with hours from the bottom of the column to its top.
    ///
    /// Those on site come first, so that their share is seen, and later days lie below earlier
    /// ones, as in the grid of days. A day that turns into one on site is among them from the
    /// beginning.
    var stack: [Entry] {
        let worked = days.reversed().filter { $0.hours > 0 }
        return worked.filter { $0.look.onSite > 0 } + worked.filter { $0.look.onSite <= 0 }
    }

    /// The days that have a block in the grid but no hours, such as a day with only a commute.
    var idle: [Entry] { days.filter { $0.look.block > 0 && $0.hours == 0 } }

    /// The sum of the hours.
    var hours: Double { days.reduce(0) { $0 + $1.hours } }
    /// Whether the hours reach the target as both are written: in tenths, a half rounded up.
    ///
    /// So the picture never says that a week falls short whose figures are equal.
    var reachesTarget: Bool {
        target.map { Self.tenths(hours) >= Self.tenths($0) } ?? false
    }
    /// How much of any day on site there is in the column, from 0 to 1.
    var onSite: Double { days.reduce(0) { max($0, $1.look.siteInColumn) } }

    private static func tenths(_ hours: Double) -> Double {
        (hours * tenthsInHour + noise).rounded()
    }

    /// Returns how far a day has no way of its own into the grid, because it would have to pass a
    /// day on site or has no height in the column.
    func passing(_ entry: Entry) -> Double {
        let passed = days.prefix { $0.weekday != entry.weekday }
        let site = passed.reduce(0) { max($0, $1.look.siteInColumn) }
        return max((1 - entry.look.onSite) * site, 1 - entry.look.stands)
    }
}

extension WeekColumn.Entry {
    /// Creates a day at rest.
    init(weekday: Weekday, hours: Double, kind: DayKind?, isOff: Bool, isCertain: Bool) {
        let look = DayLook(
            weekday,
            hasHours: hours > 0,
            kind: kind,
            isOff: isOff,
            isCertain: isCertain,
        )
        self.init(weekday: weekday, hours: hours, look: look)
    }
}

extension WeekColumn {
    /// Creates the column of a week, or nil as long as its days are not known.
    init?(_ week: Period, _ facts: Facts) {
        guard let records = facts.records(of: week.days).content else { return nil }
        let targets = records.compactMap(\.target)
        target = targets.isEmpty ? nil : targets.reduce(.zero, +) / .hours(1)
        days = records.map { record in
            Entry(
                weekday: record.day.weekday,
                hours: record.actual / .hours(1),
                kind: facts.kind(of: record),
                isOff: record.dayOff != nil,
                isCertain: facts.cause == nil,
            )
        }
    }
}
