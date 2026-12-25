/// What the user has set about days on site.
///
/// There is one only for somebody who uses them, see `SettingsDocument.daysOnSite`. So whatever
/// needs it, such as an attendance rate, cannot be there for anybody else.
public struct DaysOnSite: Hashable, Sendable {
    /// The attendance rate that the user wants to reach in every month, or nil without a goal.
    public let goal: OnSiteGoal?

    /// Creates what somebody has set who uses days on site.
    public init(goal: OnSiteGoal?) {
        self.goal = goal
    }
}

extension SettingsDocument {
    /// What the user has set about days on site, or nil as long as no title is a commute title.
    ///
    /// It is the only place that says whether days on site are used. The titles alone decide, so
    /// there is no second choice that could contradict them.
    public var daysOnSite: DaysOnSite? {
        titles(in: .commute).isEmpty ? nil : DaysOnSite(goal: onSiteGoal)
    }
}
