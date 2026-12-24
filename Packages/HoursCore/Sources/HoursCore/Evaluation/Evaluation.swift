import Foundation

/// Evaluates the events of the device calendars by the rules that the user has set.
///
/// It keeps one record of each day, and every sum is made from them when it is asked for. So no
/// sum can disagree with its days.
///
/// While a calendar that a figure depends on is missing, the evaluation leaves the figure out.
public struct Evaluation: Sendable {
    /// The record of each day, also of those whose figures a missing work calendar withholds.
    private let records: [Day: DayRecord]
    /// The calendars without a role that have a timed event.
    private let others: [CalendarID: OtherCalendar]
    private let known: CalendarAssignment.Known
    private let clock: DayClock

    /// Creates an evaluation.
    ///
    /// - Parameters:
    ///   - days: The days to be evaluated.
    ///   - events: All events that touch these days, in any order.
    ///   - rules: What the user has set.
    ///   - clock: The clock of the time zone in which the days are counted.
    public init(
        of days: some Sequence<Day>,
        events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
        clock: DayClock,
    ) {
        let index = EventIndex(events, rules: rules, clock: clock)
        records = days.reduce(into: [:]) { $0[$1] = DayRecord(of: $1, in: index, rules: rules) }
        others = index.others
        known = rules.known
        self.clock = clock
    }

    /// Returns the sum of the target hours, or nil when no weekly target applies on any weekday.
    private static func target(of records: [DayRecord]) -> Duration? {
        let targets = records.compactMap(\.target)
        return targets.isEmpty ? nil : targets.reduce(.zero, +)
    }

    /// Returns what the calendars say about a day, or nil when the day is not evaluated or a work
    /// calendar is missing.
    public func record(of day: Day) -> DayRecord? {
        known == .nothing ? nil : records[day]
    }

    /// Returns the sums over a period, or nil when not all of its days are evaluated.
    public func summary(of period: Period) -> HoursSummary? {
        let days = period.days
        let found = evaluated(days)
        guard !found.isEmpty else { return nil }
        return HoursSummary(
            period: period,
            actual: known == .nothing ? nil : found.map(\.actual).reduce(.zero, +),
            target: Self.target(of: found),
            attendance: AttendanceRate(of: found.compactMap(\.attendance)),
            otherCalendars: others.compactMapValues { calendar in
                let hours = days.compactMap { calendar.hours[$0] }
                return hours.isEmpty ? nil : hours.reduce(.zero, +)
            },
        )
    }

    /// Returns the target hours of a period up to and including a day of it, or nil when the day
    /// lies outside the period or the period has no target hours.
    public func target(of period: Period, upTo day: Day) -> Duration? {
        let found = evaluated(period.days)
        guard period.days.contains(day), Self.target(of: found) != nil else { return nil }
        return Self.target(of: found.filter { $0.day <= day }) ?? .zero
    }

    /// Returns the timed events of an other calendar that touch a period, each one once, or none
    /// when not all days of the period are evaluated.
    public func events(of calendar: CalendarID, in period: Period) -> [CountedEvent] {
        let days = period.days
        guard let events = others[calendar]?.events, !evaluated(days).isEmpty else { return [] }
        return days.flatMap { day in
            events[day, default: []]
                .filter { day == days.lowerBound || clock.day(of: $0.time.start) == day }
        }
    }

    /// Returns how a month can still reach the on-site goal, or nil when the month is over or has
    /// no attendance rate to come.
    public func outlook(of month: Month, goal: OnSiteGoal, today: Day) -> GoalOutlook? {
        guard month.days.upperBound >= today, known == .everything else { return nil }
        let kinds = evaluated(month.days)
            .filter(\.day.weekday.isWorkingDay)
            .reduce(into: [Day: GoalOutlook.Kind]()) { kinds, record in
                let recorded = record.attendance.map(GoalOutlook.Kind.recorded)
                kinds[record.day] = recorded ?? (record.day < today ? .notRecorded : .open)
            }
        return GoalOutlook(kinds, goal: goal)
    }

    /// Returns the records of some days, or none when not all of them are evaluated.
    private func evaluated(_ days: ClosedRange<Day>) -> [DayRecord] {
        let found = days.compactMap { records[$0] }
        return found.count == days.count ? found : []
    }
}
