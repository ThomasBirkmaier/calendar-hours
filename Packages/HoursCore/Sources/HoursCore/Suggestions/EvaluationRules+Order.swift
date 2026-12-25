import Foundation

/// The order of the selected titles.
extension EvaluationRules {
    /// Returns the titles that the user has selected for a list, in the order in which the calendar
    /// has their first events in this year.
    ///
    /// Only an event before the first one of its title changes this order. Titles without an event
    /// in this year come last, in the order of the alphabet.
    ///
    /// - Parameters:
    ///   - list: The list.
    ///   - events: The events of all calendars, at least of this year.
    ///   - clock: The clock of the time zone in which the days are counted.
    ///   - today: The day of today.
    /// - Returns: The titles, each meaning once.
    public func selectedTitles(
        for list: TitleList,
        by events: some Sequence<CalendarEvent>,
        clock: DayClock,
        today: Day,
    ) -> [EventTitle] {
        let selected = titles(in: list)
        // A sentence asks for them in every frame, and one title needs no order.
        guard selected.count > 1 else { return Array(selected.values) }
        let year = Period(.year, containing: today).days
        let time =
            clock.start(of: year.lowerBound)..<clock.start(of: year.upperBound.advanced(by: 1))
        let first =
            events.lazy
            .filter { isCandidate($0, for: list) }
            .reduce(into: [EventTitle: Date]()) { first, event in
                let start = event.start ?? event.wholeDays(in: year).first.map(clock.start)
                guard let start, time.contains(start) else { return }
                first[event.title] = min(first[event.title] ?? start, start)
            }
            .reduce(into: [TitleMeaning: Date]()) { first, title in
                first[title.key.meaning] = min(
                    first[title.key.meaning] ?? title.value,
                    title.value,
                )
            }
        return
            selected
            .map { (start: first[$0.key] ?? .distantFuture, title: $0.value) }
            .sorted { ($0.start, $0.title.text) < ($1.start, $1.title.text) }
            .map(\.title)
    }
}
