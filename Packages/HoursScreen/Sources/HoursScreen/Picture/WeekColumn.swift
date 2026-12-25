public import HoursCore

/// What the strip shows of one week.
public struct WeekColumn: Hashable, Sendable {
    /// One day.
    struct Entry: Hashable {
        let weekday: Weekday
        /// The actual hours as a decimal number.
        let hours: Double
        let look: DayLook
    }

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

    /// The sum of the hours.
    var hours: Double { days.reduce(0) { $0 + $1.hours } }
    /// How much of any day on site there is, from 0 to 1.
    var onSite: Double { days.reduce(0) { max($0, $1.look.block * $1.look.onSite) } }

    /// Returns how much a day would have to pass a day on site on its way into the grid.
    func passing(_ entry: Entry) -> Double {
        let passed = days.prefix { $0.weekday != entry.weekday }
        return (1 - entry.look.onSite)
            * passed.reduce(0) { max($0, $1.look.block * $1.look.onSite) }
    }
}

extension WeekColumn.Entry {
    /// Creates a day at rest.
    init(weekday: Weekday, hours: Double, kind: DayKind?, isOff: Bool) {
        self.init(
            weekday: weekday,
            hours: hours,
            look: DayLook(weekday, hasHours: hours > 0, kind: kind, isOff: isOff),
        )
    }
}

extension WeekColumn {
    /// Creates the column of a week, or nil as long as its days are not known.
    public init?(_ week: Period, _ facts: Facts) {
        guard let records = facts.records(of: week.days).content else { return nil }
        let targets = records.compactMap(\.target)
        target = targets.isEmpty ? nil : targets.reduce(.zero, +) / .hours(1)
        days = records.map { record in
            Entry(
                weekday: record.day.weekday,
                hours: record.actual / .hours(1),
                kind: facts.kind(of: record),
                isOff: record.dayOff != nil,
            )
        }
    }
}
