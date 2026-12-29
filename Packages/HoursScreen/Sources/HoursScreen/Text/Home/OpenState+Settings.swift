import HoursCore

extension OpenState {
    /// Returns what a tap on a figure does.
    ///
    /// In a window with the settings open it asks for what this figure is set by, and closes that
    /// question again.
    ///
    /// - Parameter target: What the figure opens at other times.
    /// - Returns: The step.
    func step(to target: Place.Open) -> Step {
        guard leadsToSettings else { return .tap(target) }
        return .tap(.settings(target.basis))
    }
}

extension Place.Open {
    /// The question of the settings that has the most to do with this.
    ///
    /// The goal belongs to a month, so its rate leads there. The rates of a week and of a year only
    /// tell how days on site are known.
    var basis: Place.Question? {
        switch self {
        case .hours, .work: .calendars(.work)
        case .attendance(.month), .remaining: .goal
        case .attendance: .calendars(.commute)
        case .others, .other: .others
        case .settings(let question): question
        }
    }
}
