import Foundation

/// The events sorted by what they mean and by the day they fall on.
struct EventIndex {
    /// The days on which a commute event starts.
    private(set) var commuteStarts: Set<Day> = []
    /// The days on which a work event starts.
    private(set) var workStarts: Set<Day> = []
    /// The days off with the reason that counts first.
    private(set) var daysOff: [Day: DayOff] = [:]

    /// The work events, cut at the start of each day.
    private var work: [Day: [DateInterval]] = [:]
    /// The timed events of each other calendar, cut at the start of each day.
    private var other: [CalendarID: [Day: [DateInterval]]] = [:]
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

    /// Returns the time on a day that at least one work event covers.
    func actual(on day: Day) -> Duration {
        CoveredTime.duration(of: work[day, default: []])
    }

    /// Returns the time in a range of days that the events of each other calendar cover.
    ///
    /// A calendar whose events cover no time is left out.
    func otherCalendars(in days: ClosedRange<Day>) -> [CalendarID: Duration] {
        other
            .mapValues { intervals in
                days
                    .map { CoveredTime.duration(of: intervals[$0, default: []]) }
                    .reduce(.zero, +)
            }
            .filter { $0.value > .zero }
    }

    private mutating func addTimed(_ event: CalendarEvent, _ interval: DateInterval) {
        if rules.workCalendars.contains(event.calendar) {
            let day = clock.day(of: interval.start)
            if rules.commuteTitles.contains(event.title) {
                commuteStarts.insert(day)
            } else {
                workStarts.insert(day)
                split(interval, into: &work)
            }
        } else if rules.isOther(event.calendar) {
            split(interval, into: &other[event.calendar, default: [:]])
        }
    }

    private mutating func addAllDay(_ event: CalendarEvent, _ days: ClosedRange<Day>) {
        guard let dayOff = rules.dayOff(for: event) else { return }
        for day in days where day.weekday.isWorkingDay {
            if let known = daysOff[day], known.reason <= dayOff.reason { continue }
            daysOff[day] = dayOff
        }
    }

    private func split(_ interval: DateInterval, into days: inout [Day: [DateInterval]]) {
        for day in clock.days(in: interval) {
            if let part = clock.interval(of: day).intersection(with: interval) {
                days[day, default: []].append(part)
            }
        }
    }
}
