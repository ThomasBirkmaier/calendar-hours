/// A title that the user can select for a list.
public struct TitleOption: Hashable, Sendable {
    /// The title as the user has selected it or as one of the events has it.
    public let title: EventTitle
    /// The number of events with the title.
    public let count: Int
    /// Whether the user has selected the title.
    public let isSelected: Bool

    /// Returns the titles that the user can select for a list, each one once, the most frequent
    /// first.
    ///
    /// Selected titles stay among them even when no event has them any more.
    public static func options(
        for list: TitleList,
        in events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
    ) -> [Self] {
        let candidates = events.filter { rules.isCandidate($0, for: list) }.map(\.title)
        let found = Dictionary(grouping: candidates, by: \.meaning)
        let selected = rules.titles(in: list)
        return Set(found.keys)
            .union(selected.keys)
            .compactMap { meaning in
                let titles = found[meaning, default: []]
                return (selected[meaning] ?? titles.min { $0.text < $1.text })
                    .map { title in
                        Self(
                            title: title,
                            count: titles.count,
                            isSelected: selected[meaning] != nil,
                        )
                    }
            }
            .sorted { ($1.count, $0.title.text) < ($0.count, $1.title.text) }
    }
}
