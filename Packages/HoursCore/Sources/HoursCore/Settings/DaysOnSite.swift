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
    /// What the user has set about days on site, or nil as long as no calendar holds commutes.
    ///
    /// It is the only place that says whether days on site are used. The roles alone decide, so
    /// there is no second choice that could contradict them. A calendar with the role counts even
    /// when this device does not have it.
    public var daysOnSite: DaysOnSite? {
        assignedCalendars.values.contains(.commute) ? DaysOnSite(goal: onSiteGoal) : nil
    }
}
