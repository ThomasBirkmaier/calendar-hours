/// A title that the user can select for a list.
public struct TitleOption: Hashable, Sendable {
    /// The title as the user has selected it or as one of the events has it.
    public let title: EventTitle
    /// Whether the user has selected the title.
    public let isSelected: Bool

    /// Returns the titles that the user can select for a list, each one once, in the order of the
    /// alphabet.
    ///
    /// Selected titles stay among them even when no event has them any more.
    public static func options(
        for list: TitleList,
        in events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
    ) -> [Self] {
        let found = events.filter { rules.isCandidate($0, for: list) }.byMeaning()
        let selected = rules.titles(in: list)
        return Set(found.keys)
            .union(selected.keys)
            .compactMap { meaning in
                let titles = found[meaning, default: []].map(\.title)
                return (selected[meaning] ?? titles.min { $0.text < $1.text })
                    .map { Self(title: $0, isSelected: selected[meaning] != nil) }
            }
            .sorted { $0.title.text < $1.title.text }
    }
}
