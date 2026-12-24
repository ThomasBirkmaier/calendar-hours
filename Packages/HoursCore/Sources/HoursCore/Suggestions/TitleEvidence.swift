public import Foundation

/// A title that the user can select, with what the events say about it.
///
/// It helps the user to recognise the title. No figure depends on it.
public struct TitleEvidence: Hashable, Sendable {
    /// A quarter of the starts lie before the usual one.
    ///
    /// So it is the start in the morning for a way that is taken twice a day, and a single early
    /// start changes nothing.
    private static let partBeforeUsualStart = 4

    /// The title, with the number of its events and whether it is selected.
    public let option: TitleOption
    /// The days of this year that all-day events with the title take, each one once and the first
    /// one first.
    public let days: [Day]
    /// The start of a timed event that begins at the usual time of day, or nil without one.
    public let usualStart: Date?

    /// The number of weekdays among the days.
    public var weekdayCount: Int {
        days.count(where: \.weekday.isWorkingDay)
    }

    private init(
        _ option: TitleOption,
        _ events: [CalendarEvent],
        in year: ClosedRange<Day>,
        clock: DayClock,
    ) {
        self.option = option
        days = Set(events.flatMap { $0.wholeDays(in: year) }).sorted()
        usualStart = Self.usualStart(of: events, clock: clock)
    }

    /// Asks the events what they say about the titles that the user can select for a list.
    ///
    ///
    /// - Parameters:
    ///   - list: The list.
    ///   - events: The events of all calendars, at least of this year.
    ///   - rules: What the user has set.
    ///   - clock: The clock of the time zone in which the days are counted.
    ///   - today: The day of today.
    /// - Returns: The titles in the order in which they are offered: for commutes those with a word
    ///   that speaks for one first, for holidays by their days, and otherwise the most frequent
    ///   ones first. A selection moves no title, so nothing jumps under a finger.
    public static func all(
        for list: TitleList,
        in events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
        clock: DayClock,
        today: Day,
    ) -> [Self] {
        let candidates = events.filter { rules.isCandidate($0, for: list) }
        let byMeaning = Dictionary(grouping: candidates, by: \.title.meaning)
        let year = Period(.year, containing: today).days
        let titles = TitleOption.options(for: list, in: candidates, rules: rules)
            .map { option in
                Self(option, byMeaning[option.title.meaning, default: []], in: year, clock: clock)
            }
        switch list {
        case .commute:
            return titles.filter(\.option.speaksForCommute)
                + titles.filter { !$0.option.speaksForCommute }
        case .sickness:
            return titles
        case .holidays:
            let never = year.upperBound.advanced(by: 1)
            return titles.sorted { left, right in
                (left.days.first ?? never, left.option.title.text)
                    < (right.days.first ?? never, right.option.title.text)
            }
        }
    }

    /// Returns the number of weekdays of this year that the selected ones of some holidays take
    /// off.
    public static func daysOff(by holidays: [Self]) -> Int {
        Set(holidays.filter(\.option.isSelected).flatMap(\.days))
            .count(where: \.weekday.isWorkingDay)
    }

    private static func usualStart(of events: [CalendarEvent], clock: DayClock) -> Date? {
        let starts = events.compactMap { event -> (TimeInterval, Date)? in
            guard case .timed(let time) = event.time else { return nil }
            return (clock.timeOfDay(at: time.start), time.start)
        }
        guard !starts.isEmpty else { return nil }
        return starts.sorted { $0 < $1 }[starts.count / partBeforeUsualStart].1
    }
}
