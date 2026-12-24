/// Evaluates the events of the device calendars by the rules that the user has set.
public struct Evaluation: Sendable {
    private let index: EventIndex
    private let rules: EvaluationRules

    /// Creates an evaluation.
    ///
    /// - Parameters:
    ///   - events: The events that touch the days to be evaluated, in any order.
    ///   - rules: What the user has set.
    ///   - clock: The clock of the time zone in which the days are counted.
    public init(_ events: some Sequence<CalendarEvent>, rules: EvaluationRules, clock: DayClock) {
        index = EventIndex(events, rules: rules, clock: clock)
        self.rules = rules
    }

    /// Returns what the calendars say about a day.
    public func record(of day: Day) -> DayRecord {
        let dayOff = index.daysOff[day]
        return DayRecord(
            day: day,
            actual: index.actual(on: day),
            target: target(on: day, isOff: dayOff != nil),
            dayOff: dayOff,
            attendance: attendance(on: day, isOff: dayOff != nil),
        )
    }

    /// Returns the sums over a range of days.
    public func summary(of days: ClosedRange<Day>) -> HoursSummary {
        let records = days.map(record)
        let targets = records.compactMap(\.target)
        return HoursSummary(
            actual: records.map(\.actual).reduce(.zero, +),
            target: targets.isEmpty ? nil : targets.reduce(.zero, +),
            attendance: AttendanceRate(of: records.compactMap(\.attendance)),
            otherCalendars: index.otherCalendars(in: days),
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
        if isOff || index.commuteStarts.contains(day) { return .onSite }
        return index.workStarts.contains(day) ? .elsewhere : nil
    }
}
