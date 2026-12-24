public import HoursCore

/// What the picture above the strip shows of one week: its days with their hours and events.
public struct WeekTimes: Hashable, Sendable {
    /// The hours of the days and of the target, as the strip shows them.
    let column: WeekColumn
    /// The days from Monday to Sunday with their events.
    let days: [DayTimes]
    /// From when to when the times of day go, in whole hours.
    ///
    /// All days of the week have the same scale, so that they can be compared.
    let hours: ClosedRange<Double>

    /// Whether any day holds an event, without which there are no times of day to show.
    var hasEvents: Bool { days.contains { !$0.times.isEmpty } }
    /// Whether the calendars hold nothing for the week that the picture could show.
    var isEmpty: Bool { !hasEvents && days.allSatisfy(\.dayOff.isEmpty) }

    /// Creates the week, or nil as long as its days are not known.
    public init?(_ week: Period, _ facts: Facts, _ formats: Formats) {
        guard let shown = WeekColumn(week, facts),
            let records = facts.records(of: week.days).content
        else { return nil }
        column = shown
        days = zip(records, shown.days).map { DayTimes($0, $1, facts, formats) }
        let times = days.flatMap(\.times)
        let usual = Design.DayTime.usual
        let first = times.map { $0.lowerBound.rounded(.down) }.reduce(usual.lowerBound, min)
        let last = times.map { $0.upperBound.rounded(.up) }.reduce(usual.upperBound, max)
        hours = first...last
    }
}
