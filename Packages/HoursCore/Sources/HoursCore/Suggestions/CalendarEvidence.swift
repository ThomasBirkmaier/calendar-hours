import Foundation

/// What the events of a calendar say about its use.
///
/// It helps the user to recognise the calendar. No figure depends on it.
public struct CalendarEvidence: Hashable, Sendable {
    /// Enough weeks that a single one with vacation does not hide the work.
    private static let weeks = 4
    private static let daysInWeek = Weekday.allCases.count

    /// The calendar hours of each day of an average week, from Monday to Sunday.
    ///
    /// It is the average of the four weeks before this one.
    public let hoursOfDays: [Duration]
    /// The number of weekdays of this year on which an all-day event of the calendar lies.
    public let fullDays: Int

    /// The calendar hours of an average week.
    public var hours: Duration {
        hoursOfDays.reduce(.zero, +)
    }

    /// Asks the events of all calendars what they say.
    ///
    /// - Parameters:
    ///   - events: The events, at least of this year and of the four weeks before this one.
    ///   - clock: The clock of the time zone in which the days are counted.
    ///   - today: The day of today.
    /// - Returns: The evidence for each calendar that has an event.
    public static func all(
        in events: some Sequence<CalendarEvent>,
        clock: DayClock,
        today: Day,
    ) -> [CalendarID: Self] {
        let monday = Period(.week, containing: today).days.lowerBound
        let past = monday.advanced(by: -weeks * daysInWeek)...monday.advanced(by: -1)
        let counted = hours(of: events, on: past, clock: clock)
        let year = Period(.year, containing: today).days
        return Dictionary(grouping: events, by: \.calendar)
            .reduce(into: [:]) { all, calendar in
                let known = counted[calendar.key, default: [:]]
                all[calendar.key] = Self(
                    hoursOfDays: Weekday.allCases.map { weekday in
                        past.filter { $0.weekday == weekday }
                            .compactMap { known[$0] }
                            .reduce(.zero, +) / weeks
                    },
                    fullDays: Set(calendar.value.flatMap { $0.wholeDays(in: year) })
                        .count(where: \.weekday.isWorkingDay),
                )
            }
    }

    /// Returns calendars in the order in which they are offered for a role: those for which more
    /// speaks come first, equal ones in the order of their names.
    ///
    /// Work and commutes have a time, so hours speak for them. Vacation and holidays take whole
    /// days.
    public static func sorted(
        _ calendars: [DeviceCalendar],
        for role: CalendarRole,
        by evidence: [CalendarID: Self],
    ) -> [DeviceCalendar] {
        let weights = evidence.mapValues { evidence in
            switch role {
            case .work, .commute: evidence.hours / .hours(1)
            case .vacation, .holidays: Double(evidence.fullDays)
            }
        }
        return calendars.sorted { left, right in
            let (one, other) = (left.description, right.description)
            return (weights[right.id] ?? 0, one.title, one.account)
                < (weights[left.id] ?? 0, other.title, other.account)
        }
    }

    /// Returns the calendar hours of each calendar on some days, whatever its role.
    private static func hours(
        of events: some Sequence<CalendarEvent>,
        on days: ClosedRange<Day>,
        clock: DayClock,
    ) -> [CalendarID: [Day: Duration]] {
        let interval = clock.interval(of: days)
        let touching = events.filter { event in
            if case .timed(let time) = event.time { time.intersects(interval) } else { false }
        }
        let nothing = SettingsDocument()
        let rules = EvaluationRules(
            nothing,
            calendars: CalendarAssignment(nothing, calendars: []),
        )
        return EventIndex(touching, rules: rules, clock: clock).others.mapValues(\.hours)
    }
}
