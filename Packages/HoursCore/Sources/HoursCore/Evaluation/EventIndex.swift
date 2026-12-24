import Foundation

/// The events sorted by what they mean and by the days they touch.
struct EventIndex {
    /// The days on which a commute event starts.
    private(set) var commuteStarts: Set<Day> = []
    /// The days on which a work event starts.
    private(set) var workStarts: Set<Day> = []
    /// The days off with the reason that counts first.
    private(set) var daysOff: [Day: DayOff] = [:]

    /// The work events and commute events of each day.
    private var work: [Day: [CountedEvent]] = [:]
    /// The timed events of each other calendar.
    private var other: [CalendarID: [Day: [CountedEvent]]] = [:]
    private let rules: EvaluationRules
    private let clock: DayClock

    init(_ events: some Sequence<CalendarEvent>, rules: EvaluationRules, clock: DayClock) {
        self.rules = rules
        self.clock = clock
        for event in events {
            switch event.time {
            case .timed(let interval): addTimed(event, interval)
            case .allDay(let days): addAllDay(event, days)
            }
        }
    }

    private static func sort(
        _ event: CountedEvent,
        on touched: ClosedRange<Day>,
        into days: inout [Day: [CountedEvent]],
    ) {
        for day in touched {
            days[day, default: []].append(event)
        }
    }

    /// Returns the time on a day that at least one work event covers.
    func actual(on day: Day) -> Duration {
        covered(by: events(on: day).filter { !$0.isCommute }, on: day)
    }

    /// Returns the work events and commute events that touch a day.
    func events(on day: Day) -> [CountedEvent] {
        work[day, default: []].sorted()
    }

    /// Returns the time in a range of days that the events of each other calendar cover, without
    /// the calendars that have no timed event there.
    func otherCalendars(in days: ClosedRange<Day>) -> [CalendarID: Duration] {
        other
            .filter { calendar in days.contains { calendar.value[$0] != nil } }
            .mapValues { events in
                days.map { covered(by: events[$0, default: []], on: $0) }.reduce(.zero, +)
            }
    }

    /// Returns the timed events of an other calendar that touch a range of days, each one once.
    func events(of calendar: CalendarID, in days: ClosedRange<Day>) -> [CountedEvent] {
        let events = other[calendar, default: [:]]
        return days.flatMap { day in
            events[day, default: []]
                .filter { day == days.lowerBound || clock.day(of: $0.time.start) == day }
                .sorted()
        }
    }

    private func covered(by events: [CountedEvent], on day: Day) -> Duration {
        guard !events.isEmpty else { return .zero }
        let whole = clock.interval(of: day)
        return CoveredTime.duration(of: events.compactMap { $0.time.intersection(with: whole) })
    }

    private mutating func addTimed(_ event: CalendarEvent, _ interval: DateInterval) {
        switch rules.roles[event.calendar] {
        case .work:
            let counted = CountedEvent(
                title: event.title,
                time: interval,
                isCommute: rules.isCommute(event),
            )
            let start = clock.day(of: interval.start)
            if counted.isCommute { commuteStarts.insert(start) } else { workStarts.insert(start) }
            Self.sort(counted, on: clock.days(in: interval), into: &work)
        case nil:
            let counted = CountedEvent(title: event.title, time: interval, isCommute: false)
            Self.sort(
                counted,
                on: clock.days(in: interval),
                into: &other[event.calendar, default: [:]],
            )
        case .vacation, .holidays:
            break
        }
    }

    private mutating func addAllDay(_ event: CalendarEvent, _ days: ClosedRange<Day>) {
        guard let dayOff = rules.dayOff(for: event) else { return }
        for day in days where day.weekday.isWorkingDay {
            if let known = daysOff[day], known.reason <= dayOff.reason { continue }
            daysOff[day] = dayOff
        }
    }
}
