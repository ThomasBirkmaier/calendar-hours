import Foundation

/// The events sorted by what they mean and by the days they touch, from which the days are
/// evaluated.
struct EventIndex {
    /// What a timed event has to do with one of the days it touches.
    struct Share {
        let event: CountedEvent
        /// The part of the event that lies on the day.
        let time: DateInterval?
        /// Whether it is the first share of the event, so that each event is found once.
        let isFirst: Bool
    }

    /// The days off with the reason that counts first.
    private(set) var daysOff: [Day: DayOff] = [:]

    /// The days on which a commute event starts.
    private var commuteStarts: Set<Day> = []
    /// The days on which a work event starts.
    private var workStarts: Set<Day> = []
    /// The work events and commute events of each day.
    private(set) var work: [Day: [Share]] = [:]
    /// The timed events of each other calendar, by the days they touch.
    ///
    /// An other calendar has no role, and the user has not left it out. This is the only place that
    /// skips those that are left out.
    private(set) var other: [CalendarID: [Day: [Share]]] = [:]
    /// The days that count, in ranges of which no two share a day.
    ///
    /// Nobody asks for the others, and an event can last until the year 9999.
    private let days: [ClosedRange<Day>]
    private let rules: EvaluationRules
    private let clock: DayClock

    /// The other calendars that have a timed event.
    var others: [CalendarID: OtherCalendar] {
        other.mapValues { days in
            OtherCalendar(
                hours: days.mapValues(Self.hours),
                events: days.mapValues { $0.map(\.event).sorted() },
            )
        }
    }

    init(
        _ events: some Sequence<CalendarEvent>,
        on days: [ClosedRange<Day>],
        rules: EvaluationRules,
        clock: DayClock,
    ) {
        self.days = days
        self.rules = rules
        self.clock = clock
        for event in events {
            switch event.time {
            case .timed(let interval): addTimed(event, interval)
            case .allDay(let days): addAllDay(event, days)
            }
        }
    }

    /// Returns the time that at least one of the shares of a day covers.
    static func hours(of shares: [Share]) -> Duration {
        CoveredTime.duration(of: shares.compactMap(\.time))
    }

    /// Returns the work events and commute events that touch a day, the earliest one first.
    func events(on day: Day) -> [CountedEvent] {
        work[day, default: []].map(\.event).sorted()
    }

    /// Returns the time on a day that at least one work event covers.
    func actual(on day: Day) -> Duration {
        Self.hours(of: work[day, default: []].filter { !$0.event.isCommute })
    }

    /// Returns the time on a day that at least one work event or commute event covers.
    func withCommute(on day: Day) -> Duration {
        Self.hours(of: work[day, default: []])
    }

    /// Returns what a day is for the attendance rate, or nil when it is no recorded day.
    func attendance(on day: Day) -> DayRecord.Attendance? {
        guard day.weekday.isWorkingDay else { return nil }
        if commuteStarts.contains(day) { return .onSite }
        if daysOff[day] != nil { return .dayOff }
        return workStarts.contains(day) ? .atHome : nil
    }

    /// Returns those of the days of an event that count.
    private func counting(_ touched: ClosedRange<Day>) -> [Day] {
        days.filter(touched.overlaps).flatMap { Array(touched.clamped(to: $0)) }
    }

    /// Returns the days that an event touches with its share of each.
    ///
    /// Most events lie on one day and need no cut, for which the clock would have to find out when
    /// the day starts and ends.
    private func shares(of event: CountedEvent) -> [(Day, Share)] {
        let touched = clock.days(in: event.time)
        guard touched.count > 1 else {
            return [(touched.lowerBound, Share(event: event, time: event.time, isFirst: true))]
        }
        let counted = counting(touched)
        return counted.map { day in
            (
                day,
                Share(
                    event: event,
                    time: event.time.intersection(with: clock.interval(of: day)),
                    isFirst: day == counted.first,
                ),
            )
        }
    }

    private mutating func addTimed(_ event: CalendarEvent, _ interval: DateInterval) {
        let role = rules.roles[event.calendar]
        let counted = CountedEvent(
            title: event.title,
            time: interval,
            isCommute: role == .commute,
        )
        switch role {
        case .work, .commute:
            let start = clock.day(of: interval.start)
            if counted.isCommute { commuteStarts.insert(start) } else { workStarts.insert(start) }
            for (day, share) in shares(of: counted) {
                work[day, default: []].append(share)
            }
        case nil:
            guard !rules.leftOut.contains(event.calendar) else { return }
            for (day, share) in shares(of: counted) {
                other[event.calendar, default: [:]][day, default: []].append(share)
            }
        case .vacation, .holidays:
            break
        }
    }

    private mutating func addAllDay(_ event: CalendarEvent, _ days: ClosedRange<Day>) {
        guard let dayOff = rules.dayOff(for: event) else { return }
        for day in counting(days) where day.weekday.isWorkingDay {
            if let known = daysOff[day], known.reason <= dayOff.reason { continue }
            daysOff[day] = dayOff
        }
    }
}
