public import HoursCore

/// What the strip shows of one week.
public struct WeekColumn: Hashable, Sendable {
    /// One day.
    struct Entry: Hashable {
        let weekday: Weekday
        /// The actual hours as a decimal number.
        let hours: Double
        /// What the day is for the attendance rate, or nil at a weekend and for somebody who does
        /// not use days on site.
        let kind: DayKind?
        /// Whether the day is off.
        let isOff: Bool
        /// How much of the day is filled in the picture: all of it on site and nothing at home, or
        /// a part while it turns from one to the other.
        let onSite: Double

        /// Whether the day is on site.
        var isOnSite: Bool { kind == .recorded(.onSite) }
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
    /// ones, as in the grid of days.
    var stack: [Entry] {
        let worked = days.reversed().filter { $0.hours > 0 }
        return worked.filter(\.isOnSite) + worked.filter { !$0.isOnSite }
    }

    /// The sum of the hours.
    var hours: Double { days.reduce(0) { $0 + $1.hours } }

    /// Returns whether a day would have to pass a day on site on its way into the grid.
    func passes(_ entry: Entry) -> Bool {
        !entry.isOnSite
            && stack.contains { $0.isOnSite && $0.weekday.rawValue < entry.weekday.rawValue }
    }
}

extension WeekColumn.Entry {
    /// Creates a day at rest.
    init(weekday: Weekday, hours: Double, kind: DayKind?, isOff: Bool) {
        self.init(
            weekday: weekday,
            hours: hours,
            kind: kind,
            isOff: isOff,
            onSite: kind == .recorded(.onSite) ? 1 : 0,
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
