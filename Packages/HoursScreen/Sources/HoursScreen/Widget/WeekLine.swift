import HoursCore

/// The line of a week in a widget, in parts of its length: the hours of the days one after the
/// other, and the target hours.
public struct WeekLine: Hashable, Sendable {
    /// The days with hours, from Monday on.
    public let blocks: [Block]
    /// Where the last of the days ends.
    public let filled: Double
    /// Where the target hours end, or nil when there are none to work or a cause withholds them.
    public let target: Double?

    /// Creates the line of a week, or nil as long as nobody knows its days and when it is off as a
    /// whole.
    ///
    /// With the room of the attendance rates it is wider as soon as there are none.
    init?(of week: Period, _ facts: Facts, hasRoomOfRates: Bool) {
        guard !facts.isOff(week), let records = facts.records(of: week.days).content else {
            return nil
        }
        let actual = records.map(\.actual).reduce(.zero, +)
        let summary = facts.knows(.targetHours) ? facts.summary(of: week).content : nil
        let expected = summary?.target ?? .zero
        // In two such weeks the same hours are equally long. Only where the line has taken the
        // width of the rates its target stands above those of the month and of the year, as in the
        // app.
        let isWide = hasRoomOfRates && !facts.countsDaysOnSite
        let whole = isWide ? facts.wholeLine(of: week) : nil
        let length = max(whole ?? .hours(Design.WeekLine.leastHours), actual, expected)
        var before = Duration.zero
        var days: [Block] = []
        for record in records where record.actual > .zero {
            let part = record.actual / length
            days.append(
                Block(record, from: before / length, part, isAlike: !facts.countsDaysOnSite)
            )
            before += record.actual
        }
        blocks = days
        filled = actual / length
        target = expected > .zero ? expected / length : nil
    }
}
