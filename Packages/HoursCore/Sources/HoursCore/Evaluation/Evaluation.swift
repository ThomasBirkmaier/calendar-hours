/// Evaluates the events of the device calendars by the rules that the user has set.
///
/// While a calendar that a figure depends on is missing, the evaluation leaves the figure out.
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

    /// Returns the sum of the target hours, or nil when no weekly target applies on any weekday.
    private static func target(of records: [DayRecord]) -> Duration? {
        let targets = records.compactMap(\.target)
        return targets.isEmpty ? nil : targets.reduce(.zero, +)
    }

    /// Returns what the calendars say about a day, or nil when the day is not evaluated or a work
    /// calendar is missing.
    public func record(of day: Day) -> DayRecord? {
        guard days.contains(day), rules.known != .nothing else { return nil }
        let dayOff = index.daysOff[day]
        return DayRecord(
            day: day,
            actual: index.actual(on: day),
            target: target(on: day, isOff: dayOff != nil),
            dayOff: dayOff,
            attendance: attendance(on: day, isOff: dayOff != nil),
            events: index.events(on: day),
        )
    }

    /// Returns the sums over a period, or nil when not all of its days are evaluated.
    public func summary(of period: Period) -> HoursSummary? {
        guard isEvaluated(period.days) else { return nil }
        let records = period.days.compactMap(record)
        return HoursSummary(
            period: period,
            actual: rules.known == .nothing ? nil : records.map(\.actual).reduce(.zero, +),
            target: Self.target(of: records),
            attendance: AttendanceRate(of: records.compactMap(\.attendance)),
            otherCalendars: index.otherCalendars(in: period.days),
        )
    }

    /// Returns the target hours of a period up to and including a day of it, or nil when the day
    /// lies outside the period or the period has no target hours.
    public func target(of period: Period, upTo day: Day) -> Duration? {
        guard isEvaluated(period.days), period.days.contains(day) else { return nil }
        let records = period.days.compactMap(record)
        guard Self.target(of: records) != nil else { return nil }
        return Self.target(of: records.filter { $0.day <= day }) ?? .zero
    }

    /// Returns the timed events of an other calendar that touch a period, each one once, or none
    /// when not all days of the period are evaluated.
    public func events(of calendar: CalendarID, in period: Period) -> [CountedEvent] {
        isEvaluated(period.days) ? index.events(of: calendar, in: period.days) : []
    }

    /// Returns how a month can still reach the on-site goal, or nil when the month is over or has
    /// no attendance rate to come.
    public func outlook(of month: Month, goal: OnSiteGoal, today: Day) -> GoalOutlook? {
        guard month.days.upperBound >= today, rules.known == .everything, isEvaluated(month.days)
        else { return nil }
        let weekdays = month.days.filter(\.weekday.isWorkingDay)
        let kinds = weekdays.compactMap(record)
            .reduce(into: [Day: GoalOutlook.Kind]()) { kinds, record in
                let recorded = record.attendance.map(GoalOutlook.Kind.recorded)
                kinds[record.day] = recorded ?? (record.day < today ? .notRecorded : .open)
            }
        return GoalOutlook(kinds, goal: goal)
    }

    private func isEvaluated(_ range: ClosedRange<Day>) -> Bool {
        days.contains(range.lowerBound) && days.contains(range.upperBound)
    }

    private func target(on day: Day, isOff: Bool) -> Duration? {
        guard rules.known == .everything, day.weekday.isWorkingDay,
            let weekly = rules.targets.target(on: day)
        else { return nil }
        return isOff ? .zero : weekly / Weekday.workingDayCount
    }

    private func attendance(on day: Day, isOff: Bool) -> DayRecord.Attendance? {
        guard rules.known == .everything, day.weekday.isWorkingDay else { return nil }
        if index.commuteStarts.contains(day) { return .onSite }
        if isOff { return .dayOff }
        return index.workStarts.contains(day) ? .atHome : nil
    }
}
