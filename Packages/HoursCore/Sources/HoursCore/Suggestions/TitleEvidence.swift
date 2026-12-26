/// A title that the user can select, with what the events say about it.
///
/// It helps the user to recognise the title. No figure depends on it. Only the events of this year
/// count, because a reading holds others only while they are on show.
public struct TitleEvidence: Hashable, Sendable {
    /// The title and whether it is selected.
    public let option: TitleOption
    /// The days of this year that the events with the title take, each one once and the first one
    /// first.
    public let days: [Day]

    /// The weekdays among the days, because on the others nothing is off.
    public var weekdays: [Day] {
        days.filter(\.weekday.isWorkingDay)
    }

    /// Asks the events what they say about the titles that the user can select for a list.
    ///
    /// - Parameters:
    ///   - list: The list.
    ///   - events: The events of all calendars, at least of this year.
    ///   - rules: What the user has set.
    ///   - today: The day of today.
    /// - Returns: The titles in the order in which they are offered: for sickness those with the
    ///   most weekdays first, for holidays by their days. A selection moves no title, so nothing
    ///   jumps under a finger.
    public static func all(
        for list: TitleList,
        in events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
        today: Day,
    ) -> [Self] {
        let candidates = events.filter { rules.isCandidate($0, for: list) }
        let byMeaning = candidates.byMeaning()
        let year = Period(.year, containing: today).days
        let titles = TitleOption.options(for: list, in: candidates, rules: rules)
            .map { option in
                let taken = byMeaning[option.title.meaning, default: []]
                    .flatMap { $0.wholeDays(in: year) }
                return Self(option: option, days: Set(taken).sorted())
            }
        switch list {
        case .sickness:
            return titles.sorted { left, right in
                (right.weekdays.count, left.option.title.text)
                    < (left.weekdays.count, right.option.title.text)
            }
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
}
