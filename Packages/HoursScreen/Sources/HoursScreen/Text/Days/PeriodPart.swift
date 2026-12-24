public import HoursCore

/// A week of the month or a month of the year that the strip frames.
public struct PeriodPart: Hashable, Sendable, Identifiable {
    /// The whole week or the month.
    public let id: Period
    /// The name, for a week with its dates.
    public let name: PeriodName
    /// The hours or the attendance rate, such as “16”.
    public let value: Slot<String>
    /// Whether the person reads this part at the moment.
    public let isSelected: Bool
    /// Whether today lies in it.
    public let isCurrent: Bool
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does: it leads to the week of today or to the first week of the part, and leaves
    /// the one that the person reads where it is.
    public let step: Step

    /// Creates a part with its figure, beside the day that the person reads.
    init(
        _ part: Period,
        _ figure: (value: Slot<String>, spoken: String),
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        id = part
        name = facts.name(of: part, formats)
        value = figure.value
        isSelected = part.days.contains(day)
        isCurrent = part.days.contains(facts.moment.today)
        spoken = Wording.sentence(name.spoken, [figure.spoken])
        let entry = isSelected ? day : Weeks.entry(to: part, today: facts.moment.today)
        step = .visit(week: Weeks.number(of: entry))
    }
}

extension Period {
    /// The weeks that hold a day of a month, or the months of a year.
    var parts: [Self] {
        unit == .year
            ? (days.lowerBound.month...days.upperBound.month)
                .map { Self(.month, containing: $0.first) }
            : Weeks.touching(self).map(Weeks.week)
    }
}
