/// Evaluates the events of the device calendars by the rules that the user has set.
public struct Evaluation: Sendable {
    /// The days that can be evaluated.
    public let days: ClosedRange<Day>

    private let index: EventIndex
    private let rules: EvaluationRules

    /// Creates an evaluation.
    ///
    /// - Parameters:
    ///   - days: The days to be evaluated.
    ///   - events: All events that touch these days, in any order.
    ///   - rules: What the user has set.
    ///   - clock: The clock of the time zone in which the days are counted.
    public init(
        of days: ClosedRange<Day>,
        events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
        clock: DayClock,
    ) {
        self.days = days
        self.rules = rules
        index = EventIndex(events, rules: rules, clock: clock)
    }

    /// Returns what the calendars say about a day, or nil when the day is not evaluated.
    public func record(of day: Day) -> DayRecord? {
        guard days.contains(day) else { return nil }
        let dayOff = index.daysOff[day]
        return DayRecord(
            day: day,
            actual: index.actual(on: day),
            target: target(on: day, isOff: dayOff != nil),
            dayOff: dayOff,
            attendance: attendance(on: day, isOff: dayOff != nil),
        )
    }

    /// Returns the sums over a period, or nil when not all of its days are evaluated.
    public func summary(of period: Period) -> HoursSummary? {
        let records = period.days.compactMap(record)
        guard records.count == period.days.count else { return nil }
        let targets = records.compactMap(\.target)
        return HoursSummary(
            period: period,
            actual: records.map(\.actual).reduce(.zero, +),
            target: targets.isEmpty ? nil : targets.reduce(.zero, +),
            attendance: AttendanceRate(of: records.compactMap(\.attendance)),
            otherCalendars: index.otherCalendars(in: period.days),
        )
    }

    private func target(on day: Day, isOff: Bool) -> Duration? {
        guard day.weekday.isWorkingDay, let weekly = rules.targets.target(on: day) else {
            return nil
        }
        return isOff ? .zero : weekly / Weekday.workingDayCount
    }

    private func attendance(on day: Day, isOff: Bool) -> DayRecord.Attendance? {
        guard day.weekday.isWorkingDay else { return nil }
        if isOff { return .dayOff }
        if index.commuteStarts.contains(day) { return .onSite }
        return index.workStarts.contains(day) ? .atHome : nil
    }
}
