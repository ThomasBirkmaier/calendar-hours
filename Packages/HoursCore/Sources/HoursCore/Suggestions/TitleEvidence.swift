public import Foundation

/// A title that the user can select, with what the events say about it.
///
/// It helps the user to recognise the title. No figure depends on it. Only the events of this year
/// count, because a reading holds others only while they are on show.
public struct TitleEvidence: Hashable, Sendable {
    /// A quarter of the starts lie before the usual one.
    ///
    /// So it is the start in the morning for a way that is taken twice a day, and a single early
    /// start changes nothing.
    private static let partBeforeUsualStart = 4

    /// The title and whether it is selected.
    public let option: TitleOption
    /// The number of timed events with the title that start in this year.
    public let timedCount: Int
    /// The days of this year that all-day events with the title take, each one once and the first
    /// one first.
    public let days: [Day]
    /// The start of one of the timed events that begins at the usual time of day, or nil without
    /// one.
    public let usualStart: Date?
    /// When the first event with the title begins in this year, or nil without one.
    ///
    /// It gives several titles an order that no new event changes.
    public let firstStart: Date?

    /// The weekdays among the days, because on the others nothing is off.
    public var weekdays: [Day] {
        days.filter(\.weekday.isWorkingDay)
    }

    private init(
        _ option: TitleOption,
        _ events: [CalendarEvent],
        in year: ClosedRange<Day>,
        clock: DayClock,
    ) {
        self.option = option
        days = Set(events.flatMap { $0.wholeDays(in: year) }).sorted()
        let starts = events.compactMap(\.start).filter { year.contains(clock.day(of: $0)) }
        timedCount = starts.count
        usualStart = Self.usual(starts, clock: clock)
        firstStart = (starts + days.prefix(1).map(clock.start)).min()
    }

    /// Asks the events what they say about the titles that the user can select for a list.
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
        let byMeaning = candidates.byMeaning()
        let year = Period(.year, containing: today).days
        let titles = TitleOption.options(for: list, in: candidates, rules: rules)
            .map { option in
                Self(option, byMeaning[option.title.meaning, default: []], in: year, clock: clock)
            }
        switch list {
        case .commute:
            let frequent = mostFrequentFirst(titles, by: \.timedCount)
            return frequent.filter(\.option.speaksForCommute)
                + frequent.filter { !$0.option.speaksForCommute }
        case .sickness:
            return mostFrequentFirst(titles, by: \.weekdays.count)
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

    /// Returns titles by one of their numbers, those with the same number in the order of the
    /// alphabet.
    private static func mostFrequentFirst(_ titles: [Self], by number: (Self) -> Int) -> [Self] {
        titles.sorted { left, right in
            (number(right), left.option.title.text) < (number(left), right.option.title.text)
        }
    }

    private static func usual(_ starts: [Date], clock: DayClock) -> Date? {
        guard !starts.isEmpty else { return nil }
        let sorted = starts.map { (clock.timeOfDay(at: $0), $0) }.sorted { $0 < $1 }
        return sorted[starts.count / partBeforeUsualStart].1
    }
}
