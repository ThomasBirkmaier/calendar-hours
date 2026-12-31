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
    /// How much of the hours is on days on site, or nil for somebody who does not use days on site
    /// and as long as nobody knows it.
    public let onSite: Double?

    /// Creates the line of a week, or nil as long as nobody knows its days and when it is off as a
    /// whole.
    ///
    /// - Parameters:
    ///   - week: The week.
    ///   - room: The hours for which the line has room, if the week does not need more.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers.
    init?(of week: Period, room: Duration, _ facts: Facts, _ formats: Formats) {
        guard !facts.isOff(week), let records = facts.records(of: week.days).content else {
            return nil
        }
        let actual = records.map(\.actual).reduce(.zero, +)
        let summary = facts.knows(.targetHours) ? facts.summary(of: week).content : nil
        let expected = summary?.target ?? .zero
        let length = max(room, actual, expected)
        var before = Duration.zero
        var days: [Block] = []
        for record in records where record.actual > .zero {
            let place = (before / length, record.actual / length)
            days.append(Block(record, at: place, facts, formats))
            before += record.actual
        }
        blocks = days
        filled = actual / length
        target = expected > .zero ? expected / length : nil
        let siteDays = days.filter(\.isFilled).map(\.length)
        onSite = facts.tellsDaysOnSite ? siteDays.reduce(0, +) : nil
    }
}
