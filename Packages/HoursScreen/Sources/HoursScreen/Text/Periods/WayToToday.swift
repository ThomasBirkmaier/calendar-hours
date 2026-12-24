import HoursCore

/// The button that leads back to today.
public struct WayToToday: Hashable, Sendable {
    /// The words of the button.
    public let button: StepText
    /// Whether today lies ahead, so that the arrow on the button points into the future.
    public let isAhead: Bool

    /// Creates the button for a week, or nil when the week holds today.
    init?(from week: Period, today: Day) {
        guard !week.days.contains(today) else { return nil }
        button = StepText(text: Wording.Home.today, spoken: Wording.Home.spokenToday, step: .today)
        isAhead = week.days.upperBound < today
    }
}
