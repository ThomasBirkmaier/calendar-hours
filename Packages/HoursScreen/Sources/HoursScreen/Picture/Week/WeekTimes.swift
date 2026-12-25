import HoursCore

/// What the picture above the strip shows of one week: its days with their hours and events.
struct WeekTimes {
    /// The hours of the days and of the target, as the strip shows them.
    let column: WeekColumn
    /// The days from Monday to Sunday with their events.
    let days: [DayTimes]
    /// From when to when the times of day go, in whole hours.
    ///
    /// All days of the week have the same scale, so that they can be compared.
    let hours: ClosedRange<Double>
    /// The hours of a whole working day, for which a day off has room in the line.
    let workingDay: Double
    /// Whether the calendars hold nothing for the week, which its note says for all days.
    let isEmpty: Bool
    /// How far its hours still are on their way to those of another reading, from 1 to 0.
    ///
    /// What is decided only once for hours at rest waits for that.
    var settles = 0.0

    /// Whether any day holds an event, without which there are no times of day to show.
    var hasEvents: Bool { days.contains { !$0.times.isEmpty } }

    /// Creates the week above its column, or nil as long as its days are not known.
    init?(_ week: Period, above column: WeekColumn?, _ facts: Facts, _ formats: Formats) {
        guard let column, let records = facts.records(of: week.days).content else { return nil }
        self.column = column
        days = zip(records, column.days).map { DayTimes($0, $1, facts, formats) }
        let times = days.flatMap(\.times)
        let usual = Design.DayTime.usual
        let first = times.map { $0.lowerBound.rounded(.down) }.reduce(usual.lowerBound, min)
        let last = times.map { $0.upperBound.rounded(.up) }.reduce(usual.upperBound, max)
        hours = first...last
        workingDay = Self.workingDay(in: week, facts)
        isEmpty = facts.holdNothing(in: records)
    }

    /// Returns the hours of a day by the weekly target, which a week with days off falls short of.
    private static func workingDay(in week: Period, _ facts: Facts) -> Double {
        let workingDays = week.days.filter(\.weekday.isWorkingDay)
        let targets =
            workingDays
            .compactMap { facts.reading.content?.rules.targets.target(on: $0) }
            .filter { $0 > .zero }
        guard !targets.isEmpty else { return Design.DayLine.day }
        // Each of them counts for a whole week, and a new one can begin in the middle of it.
        return targets.reduce(.zero, +) / .hours(targets.count * workingDays.count)
    }
}

extension StripPicture {
    /// Returns what stands above the strip in a pose while a week is read, or nil as long as its
    /// days are not known.
    func times(of week: Int, in pose: Pose) -> WeekTimes? {
        let texts = texts(in: pose)
        let columns = columns(in: pose)
        let days = Weeks.week(week)
        var times = WeekTimes(days, above: columns[week], texts.facts, texts.formats)
        if columns.changes(week) {
            times?.settles = 1 - columns.part.part(of: Design.WeekChange.settled)
        }
        return times
    }
}
