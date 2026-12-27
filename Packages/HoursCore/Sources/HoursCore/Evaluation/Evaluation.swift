/// Evaluates the events of the device calendars by the rules that the user has set.
///
/// It keeps one record of each day and the days of each title, and every sum is made from them when
/// it is asked for. So no sum can disagree with its days.
///
/// While a calendar that a figure depends on is missing, the evaluation leaves the figure out.
public struct Evaluation: Sendable {
    /// The titles of the timed events of each other calendar, and under nil those of the work
    /// events, in the order of the alphabet.
    let titles: [CalendarID?: [TitleEvents]]
    let clock: DayClock

    /// The record of each day, also of those whose figures a missing work calendar withholds.
    private let records: [Day: DayRecord]
    /// The other calendars that have a timed event.
    private let others: [CalendarID: OtherCalendar]
    private let rules: EvaluationRules

    /// Whether any other calendar has a timed event.
    public var hasOtherCalendars: Bool { !others.isEmpty }

    /// Creates an evaluation.
    ///
    /// - Parameters:
    ///   - days: The days to be evaluated, in ranges of which no two share a day.
    ///   - events: All events that touch these days, in any order.
    ///   - rules: What the user has set.
    ///   - clock: The clock of the time zone in which the days are counted.
    public init(
        of days: [ClosedRange<Day>],
        events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
        clock: DayClock,
    ) {
        let index = EventIndex(events, on: days, rules: rules, clock: clock)
        records = days.joined()
            .reduce(into: [:]) { $0[$1] = DayRecord(of: $1, in: index, rules: rules) }
        others = index.others
        titles = index.titles
        self.rules = rules
        self.clock = clock
    }

    /// Returns the sum of the time with the commute, or nil without a commute event.
    ///
    /// One is enough, also when work covers all of it: the figure then says that it adds nothing.
    private static func withCommute(of records: [DayRecord]) -> Duration? {
        guard records.contains(where: { $0.events.contains(where: \.isCommute) }) else {
            return nil
        }
        return records.map(\.withCommute).reduce(.zero, +)
    }

    /// Returns the sum of the target hours, or nil when no weekly target applies on any weekday.
    private static func target(of records: [DayRecord]) -> Duration? {
        let targets = records.compactMap(\.target)
        return targets.isEmpty ? nil : targets.reduce(.zero, +)
    }

    /// Returns whether all of some days are evaluated, whatever a missing calendar leaves open.
    public func covers(_ days: ClosedRange<Day>) -> Bool {
        days.allSatisfy { records[$0] != nil }
    }

    /// Returns what the calendars say about a day, or nil when the day is not evaluated or a work
    /// calendar is missing.
    public func record(of day: Day) -> DayRecord? {
        rules.knows(.actualHours) ? records[day] : nil
    }

    /// Returns the sums over a period, or nil when not all of its days are evaluated.
    public func summary(of period: Period) -> HoursSummary? {
        let days = period.days
        let found = evaluated(days)
        guard !found.isEmpty else { return nil }
        return HoursSummary(
            period: period,
            actual: rules.knows(.actualHours)
                ? found.map(\.actual).reduce(.zero, +) : nil,
            withCommute: rules.knows(.timeWithCommute) ? Self.withCommute(of: found) : nil,
            target: Self.target(of: found),
            attendance: rules.countsAttendance
                ? AttendanceRate(of: found.compactMap(\.attendance)) : nil,
            otherCalendars: others.compactMapValues { $0.sum(over: days) },
        )
    }

    /// Returns the time that the events of an other calendar cover on some days, or nil when none
    /// of them holds a timed event or not all of them are evaluated.
    ///
    /// Unlike the sums of a period, it can tell of a week in a single month.
    public func hours(of calendar: CalendarID, on days: ClosedRange<Day>) -> Duration? {
        covers(days) ? others[calendar]?.sum(over: days) : nil
    }

    /// Returns the target hours of a period up to and including a day of it, or nil when the day
    /// lies outside the period or the period has no target hours.
    public func target(of period: Period, upTo day: Day) -> Duration? {
        let found = evaluated(period.days)
        guard period.days.contains(day), Self.target(of: found) != nil else { return nil }
        return Self.target(of: found.filter { $0.day <= day }) ?? .zero
    }

    /// Returns the timed events of an other calendar that touch a day, the earliest one first, or
    /// none when the day is not evaluated.
    public func events(of calendar: CalendarID, on day: Day) -> [CountedEvent] {
        covers(day...day) ? others[calendar]?.events[day] ?? [] : []
    }

    /// Returns the smallest number of further attendance days with which a month reaches the goal,
    /// 0 when it has reached the goal, or nil when it is over, none of its days counts or the user
    /// does not use days on site.
    ///
    /// The number can be higher than that of the open days, because the event of a past day can
    /// still be entered.
    public func remainingDays(in month: Month, goal: OnSiteGoal, today: Day) -> Int? {
        guard month.days.upperBound >= today, rules.countsAttendance else { return nil }
        let counting = evaluated(month.days)
            .compactMap { DayKind($0, today: today) }
            .filter { $0 != .notRecorded }
        guard !counting.isEmpty else { return nil }
        let attended = counting.count { $0 != .open && $0 != .recorded(.atHome) }
        let tooFew = (0...counting.count)
            .prefix { AttendanceRate.percent($0, of: counting.count) < goal.percent }
        return max(tooFew.count - attended, 0)
    }

    /// Returns the records of some days, or none when not all of them are evaluated.
    private func evaluated(_ days: ClosedRange<Day>) -> [DayRecord] {
        let found = days.compactMap { records[$0] }
        return found.count == days.count ? found : []
    }
}
