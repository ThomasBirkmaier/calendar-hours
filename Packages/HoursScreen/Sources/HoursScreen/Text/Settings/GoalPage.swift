public import HoursCore

/// The on-site goal and the switch for it.
public struct GoalPage: Hashable, Sendable {
    /// What the goal starts with until the person changes it.
    private static let usual = 60

    /// What the goal is about.
    public let title: String
    /// The goal, or nil when it is switched off.
    public let goal: SteppedFigure?
    /// Switches the goal on or off.
    public let toggle: ChangeButton

    /// Creates the page.
    ///
    /// - Parameters:
    ///   - settings: What is set.
    ///   - formats: How the device writes numbers.
    public init(_ settings: SettingsDocument, _ formats: Formats) {
        title = Wording.Targets.daysOnSite
        goal = settings.onSiteGoal.map { SteppedFigure(.goal, steps: $0.percent, formats) }
        toggle = ChangeButton(
            title: Wording.Targets.goal,
            change: .goal(goal == nil ? OnSiteGoal(percent: Self.usual) : nil),
        )
    }
}
