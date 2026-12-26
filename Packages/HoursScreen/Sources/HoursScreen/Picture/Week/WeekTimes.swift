import HoursCore

/// What the picture above the strip shows of one week: its days with their hours and events.
struct WeekTimes {
    /// The hours of the days and of the target, as the strip shows them.
    let column: WeekColumn
    /// The days from Monday to Sunday with their events.
    let days: [DayTimes]
    /// The hours of a whole working day, for which a day off has room in the line.
    let workingDay: Double
    /// Whether the calendars hold nothing for the week, which its note says for all days.
    let isEmpty: Bool
    /// The name of the calendar whose events they are, or nil for the work.
    let calendar: String?

    /// Whether any day holds an event, without which there are no times of day to show.
    var hasEvents: Bool { days.contains { !$0.times.isEmpty } }

    /// Creates the week above its column, or nil as long as its days are not known.
    init?(_ week: Period, above column: WeekColumn?, _ facts: Facts, _ formats: Formats) {
        guard let column, let records = facts.records(of: week.days).content else { return nil }
        self.column = column
        days = zip(records, column.days).map { DayTimes($0, $1, facts, formats) }
        let targets = facts.weeklyTargets(in: week)
        let weeks = targets.count * Design.Open.workingDays
        workingDay =
            targets.isEmpty ? Design.DayLine.day : targets.reduce(.zero, +) / .hours(weeks)
        isEmpty = facts.holdNothing(in: records)
        calendar = nil
    }

    /// Returns from when to when the times of day go, in whole hours: as usual, and further for an
    /// event outside.
    ///
    /// All days of the week have the same scale, so that they can be compared.
    func hours(besides usual: ClosedRange<Double>) -> ClosedRange<Double> {
        let times = days.flatMap(\.times)
        let first = times.map { $0.lowerBound.rounded(.down) }.reduce(usual.lowerBound, min)
        let last = times.map { $0.upperBound.rounded(.up) }.reduce(usual.upperBound, max)
        return first...last
    }
}

extension StripPicture {
    /// Returns what stands above the strip in a pose while a week is read.
    ///
    /// - Parameters:
    ///   - week: The number of the week.
    ///   - calendar: A calendar without a role, or nil for the work.
    ///   - pose: The pose.
    /// - Returns: The week, or nil as long as its days are not known.
    func times(of week: Int, for calendar: CalendarID?, in pose: Pose) -> WeekTimes? {
        let (texts, column) = (texts(in: pose), columns(in: pose)[week])
        let (facts, formats) = (texts.facts, texts.formats)
        let period = Weeks.week(week)
        if let calendar { return WeekTimes(period, of: calendar, facts, formats) }
        return WeekTimes(period, above: column, facts, formats)
            ?? (pose.page > 0 ? WeekTimes(unknown: period, facts, formats) : nil)
    }
}
