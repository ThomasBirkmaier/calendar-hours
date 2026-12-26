/// The order of the selected titles.
extension EvaluationRules {
    /// Returns the titles that the user has selected for a list, in the order in which the calendar
    /// has their first events in this year.
    ///
    /// Only an event before the first one of its title changes this order. Titles without an event
    /// in this year come last. Those with the same day follow the alphabet.
    ///
    /// - Parameters:
    ///   - list: The list.
    ///   - events: The events of all calendars, at least of this year.
    ///   - today: The day of today.
    /// - Returns: The titles, each meaning once.
    public func selectedTitles(
        for list: TitleList,
        by events: some Sequence<CalendarEvent>,
        today: Day,
    ) -> [EventTitle] {
        let selected = titles(in: list)
        // A sentence asks for them in every frame, and one title needs no order.
        guard selected.count > 1 else { return Array(selected.values) }
        let year = Period(.year, containing: today).days
        let first =
            events.lazy
            .filter { isCandidate($0, for: list) }
            .reduce(into: [EventTitle: Day]()) { first, event in
                guard let day = event.wholeDays(in: year).first else { return }
                first[event.title] = min(first[event.title] ?? day, day)
            }
            .reduce(into: [TitleMeaning: Day]()) { first, title in
                first[title.key.meaning] = min(
                    first[title.key.meaning] ?? title.value,
                    title.value,
                )
            }
        let never = year.upperBound.advanced(by: 1)
        return
            selected
            .map { (day: first[$0.key] ?? never, title: $0.value) }
            .sorted { ($0.day, $0.title.text) < ($1.day, $1.title.text) }
            .map(\.title)
    }
}
