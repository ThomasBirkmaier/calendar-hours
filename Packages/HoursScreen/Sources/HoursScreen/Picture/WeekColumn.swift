import HoursCore

/// What the strip shows of one week.
struct WeekColumn: Hashable {
    /// One day.
    struct Entry: Hashable {
        let weekday: Weekday
        /// The actual hours as a decimal number.
        let hours: Double
        /// What the day is for the attendance rate, or nil at a weekend, for somebody who does not
        /// use days on site and as long as a missing calendar could make it a day off.
        let kind: DayKind?
        /// Whether the day is off.
        let isOff: Bool

        /// Whether the day is filled in the picture.
        var isOnSite: Bool { kind == .recorded(.onSite) }
    }

    /// The target hours as a decimal number, or nil without a target.
    let target: Double?
    /// The days from Monday to Sunday.
    let days: [Entry]
    /// Whether it is certain which of them are off, because no calendar is missing.
    let knowsDaysOff: Bool

    /// The days with hours from the bottom of the column to its top.
    ///
    /// Those on site come first, so that their share is seen, and later days lie below earlier
    /// ones, as in the grid of days.
    var stack: [Entry] {
        let worked = days.reversed().filter { $0.hours > 0 }
        return worked.filter(\.isOnSite) + worked.filter { !$0.isOnSite }
    }

    /// The days that have a block in the grid but no hours, such as a day with only a commute.
    var idle: [Entry] { days.filter { $0.isWorked && $0.hours == 0 } }

    /// The sum of the hours.
    var hours: Double { days.reduce(0) { $0 + $1.hours } }

    /// Returns whether a day has no way of its own into the grid, because it would have to pass a
    /// day on site or has no height in the column.
    func passes(_ entry: Entry) -> Bool {
        entry.hours == 0
            || !entry.isOnSite
                && stack.contains { $0.isOnSite && $0.weekday.rawValue < entry.weekday.rawValue }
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
            )
        }
        knowsDaysOff = facts.cause == nil
    }
}
