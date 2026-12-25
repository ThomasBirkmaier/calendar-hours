import HoursCore

/// The button that leads back to today.
public struct WayToToday: Hashable, Sendable {
    /// What the way is called in a menu, which names it also while there is no button.
    public static let name = Wording.Home.goToToday

    /// The words of the button.
    public let button: TapText
    /// Whether today lies ahead, so that the arrow on the button points into the future.
    public let isAhead: Bool

    /// Creates the button for a week, or nil when the week holds today.
    init?(from week: Period, today: Day) {
        guard !week.days.contains(today) else { return nil }
        button = TapText(
            text: Wording.Home.today,
            spoken: Self.name,
            tap: .step(.today),
        )
        isAhead = week.days.upperBound < today
    }
}
