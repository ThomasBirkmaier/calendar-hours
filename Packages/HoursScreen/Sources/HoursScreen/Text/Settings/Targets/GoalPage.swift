import HoursCore

/// The on-site goal and the switch for it.
public struct GoalPage: Hashable, Sendable {
    /// What the first goal starts with until the person changes it.
    private static let usual = 60

    /// What the goal is about.
    public let title: String
    /// The goal, or nil when it is switched off.
    public let goal: SteppedFigure?
    /// Switches the goal on or off.
    ///
    /// A goal that has been switched off comes back as it was.
    public let toggle: TapText

    /// Creates the page.
    ///
    /// - Parameters:
    ///   - daysOnSite: What is set.
    ///   - lastGoal: The goal that has been switched off last, or nil.
    ///   - formats: How the device writes numbers.
    init(_ daysOnSite: DaysOnSite, lastGoal: OnSiteGoal?, _ formats: Formats) {
        title = Wording.Targets.daysOnSite
        goal = daysOnSite.goal.map { SteppedFigure(.goal, steps: $0.percent, formats) }
        let next = lastGoal ?? OnSiteGoal(percent: Self.usual)
        toggle = TapText(Wording.Targets.goal, .change(.goal(goal == nil ? next : nil)))
    }
}
