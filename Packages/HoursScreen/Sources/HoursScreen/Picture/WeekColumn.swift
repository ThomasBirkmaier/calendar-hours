public import HoursCore

/// What the strip shows of one week.
public struct WeekColumn: Hashable, Sendable {
    /// What a weekday is in the grid of days.
    enum Kind: Hashable {
        /// A commute starts on the day.
        case onSite
        /// Work starts on the day but no commute.
        case home
        /// The day is off.
        case off
        /// The day lies ahead and is not recorded yet.
        case open
        /// The day has passed and is not recorded.
        case notRecorded
    }

    /// One day.
    struct Entry: Hashable {
        let weekday: Weekday
        /// The actual hours as a decimal number.
        let hours: Double
        /// What the day is, or nil at a weekend.
        let kind: Kind?
    }

    /// The target hours as a decimal number, or nil without a target.
    let target: Double?
    /// The days from Monday to Sunday.
    let days: [Entry]

    /// The days with hours from the bottom of the column to its top.
    ///
    /// Those on site come first, so that their share is seen, and later days lie below earlier
    /// ones, as in the grid of days.
    var stack: [Entry] {
        let worked = days.reversed().filter { $0.hours > 0 }
        return worked.filter { $0.kind == .onSite } + worked.filter { $0.kind != .onSite }
    }

    /// The sum of the hours.
    var hours: Double { days.reduce(0) { $0 + $1.hours } }

    /// Returns whether a day would have to pass a day on site on its way into the grid.
    func passes(_ entry: Entry) -> Bool {
        entry.kind != .onSite
            && stack.contains { $0.kind == .onSite && $0.weekday.rawValue < entry.weekday.rawValue }
    }
}

extension WeekColumn {
    /// Creates the column of a week, or nil when the evaluation does not know all of its days.
    public init?(_ week: Period, in evaluation: Evaluation, today: Day) {
        let records = week.days.compactMap(evaluation.record)
        guard records.count == Weekday.allCases.count else { return nil }
        let targets = records.compactMap(\.target)
        target = targets.isEmpty ? nil : targets.reduce(.zero, +) / .hours(1)
        days = records.map { record in
            Entry(
                weekday: record.day.weekday,
                hours: record.actual / .hours(1),
                kind: Kind(record, today: today),
            )
        }
    }
}

extension WeekColumn.Kind {
    /// Creates the kind of a day, or nil at a weekend.
    init?(_ record: DayRecord, today: Day) {
        guard record.day.weekday.isWorkingDay else { return nil }
        self =
            switch record.attendance {
            case .onSite: .onSite
            case .atHome: .home
            case .dayOff: .off
            case nil: record.day < today ? .notRecorded : .open
            }
    }
}
