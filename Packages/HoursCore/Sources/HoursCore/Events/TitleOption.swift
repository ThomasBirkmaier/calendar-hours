/// A title that the user can select, with the number of events that have it.
public struct TitleOption: Hashable, Sendable {
    /// The title as one of the events has it.
    public let title: EventTitle
    /// The number of events with the title.
    public let count: Int
}

extension TitleOption {
    /// Returns the titles from which the user selects the commute titles.
    public static func commute(
        in events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
    ) -> [Self] {
        options(for: events.filter { rules.roles[$0.calendar] == .work && !$0.isAllDay })
    }

    /// Returns the titles from which the user selects the sick titles.
    public static func sickness(
        in events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
    ) -> [Self] {
        options(for: events.filter { rules.roles[$0.calendar] == .work && $0.isAllDay })
    }

    /// Returns the titles from which the user selects the non-working holidays.
    public static func holidays(
        in events: some Sequence<CalendarEvent>,
        rules: EvaluationRules,
    ) -> [Self] {
        options(for: events.filter { rules.roles[$0.calendar] == .holidays && $0.isAllDay })
    }

    /// Returns each title once, the most frequent one first.
    private static func options(for events: [CalendarEvent]) -> [Self] {
        Dictionary(grouping: events.map(\.title), by: \.meaning).values
            .compactMap { titles in
                titles.min { $0.text < $1.text }.map { Self(title: $0, count: titles.count) }
            }
            .sorted { ($1.count, $0.title.text) < ($0.count, $1.title.text) }
    }
}
