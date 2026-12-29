import HoursCore

/// What the strip shows of one week.
struct WeekColumn: Hashable, Sendable {
    /// One day.
    struct Entry: Hashable {
        let weekday: Weekday
        /// The actual hours as a decimal number.
        let hours: Double
        let look: DayLook
        /// Why the day is off, or was before the newest change, or nil when it is not.
        var reason: DayOff.Reason?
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
    /// How much a week that changes is one that reaches its target, from 0 to 1, or nil when its
    /// hours say it.
    var reaching: Double?
    /// For how much its line above the strip has room without days on site.
    var room = LineRoom.usual
    /// The target hours of a week without days off as a decimal number, or nil without any.
    var fullTarget: Double?
    /// Whether it tells days on site from days at home.
    var countsDaysOnSite = true
    /// Whether the days lie in their order, whatever they are, and not those on site below.
    var isInOrder = false

    /// How much of the target is seen, or 0 without one.
    var seenTarget: Double { target == nil ? 0 : targetPart }

    /// The days with hours from the bottom of the column to its top.
    ///
    /// Those on site come first, so that their share is seen, and later days lie below earlier
    /// ones, as in the grid of days and as all days lie that are alike. A day that turns into one
    /// on site is among them from the beginning.
    var stack: [Entry] {
        let worked = days.reversed().filter { $0.hours > 0 }
        guard !isInOrder else { return worked }
        return worked.filter { $0.look.filled > 0 } + worked.filter { $0.look.filled <= 0 }
    }

    /// The days that have a block in the grid but no hours, such as a day with only a commute.
    var idle: [Entry] { days.filter { $0.look.block > 0 && $0.hours == 0 } }

    /// The sum of the hours.
    var hours: Double { days.reduce(0) { $0 + $1.hours } }
    /// Whether the hours reach the target as both are written: in tenths, a half rounded up.
    ///
    /// So the picture never says that a week falls short whose figures are equal. A week that
    /// changes does so only if it does before and after.
    var reachesTarget: Bool { reached >= 1 }
    /// How much the week is one that reaches its target, from 0 to 1.
    var reached: Double { reached(target) }
    /// How much of any full day there is in the column, from 0 to 1.
    var filled: Double { days.reduce(0) { max($0, $1.look.filledInColumn) } }

    private static func tenths(_ hours: Double) -> Double {
        (hours * tenthsInHour + noise).rounded()
    }

    /// Returns how much it is one that reaches a target, which it may have only before or after a
    /// change.
    func reached(_ target: Double?) -> Double { reaching ?? (reaches(target) ? 1 : 0) }

    private func reaches(_ target: Double?) -> Bool {
        target.map { Self.tenths(hours) >= Self.tenths($0) } ?? false
    }

    /// Returns how much of the block of a day has a height in the column, from which it goes into
    /// the grid.
    ///
    /// In the order of the week nothing lies in its way, so it goes as soon as it has any.
    func stands(_ entry: Entry) -> Double {
        isInOrder && entry.hours > 0 ? 1 : entry.look.stands
    }

    /// Returns how far a day has no way of its own into the grid, because it would have to pass a
    /// day on site or has no height in the column.
    func passing(_ entry: Entry) -> Double {
        let waits = 1 - stands(entry)
        guard !isInOrder else { return waits }
        let passed = days.prefix { $0.weekday != entry.weekday }
        let site = passed.reduce(0) { max($0, $1.look.filledInColumn) }
        return max((1 - entry.look.filled) * site, waits)
    }
}

extension WeekColumn.Entry {
    /// Creates a day at rest.
    init(
        weekday: Weekday,
        hours: Double,
        kind: DayKind?,
        countsDaysOnSite: Bool,
        isOff: Bool,
        isCertain: Bool,
    ) {
        let look = DayLook(
            weekday,
            hasHours: hours > 0,
            kind: kind,
            countsDaysOnSite: countsDaysOnSite,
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
        countsDaysOnSite = facts.countsDaysOnSite
        isInOrder = !facts.countsDaysOnSite
        room = LineRoom(of: week, records, facts)
        target = targets.isEmpty ? nil : targets.reduce(.zero, +) / .hours(1)
        fullTarget = facts.reading.content?.rules.targets.target(on: week.days.lowerBound)
            .map { $0 / .hours(1) }
        days = records.map { record in
            var day = Entry(
                weekday: record.day.weekday,
                hours: record.actual / .hours(1),
                kind: facts.kind(of: record),
                countsDaysOnSite: facts.countsDaysOnSite,
                isOff: record.dayOff != nil,
                isCertain: facts.knows(.targetHours),
            )
            day.reason = record.dayOff?.reason
            return day
        }
    }
}
