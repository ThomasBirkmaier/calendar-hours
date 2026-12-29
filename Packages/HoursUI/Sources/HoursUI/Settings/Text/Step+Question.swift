import HoursScreen

extension Step {
    /// The question of the settings that it opens, or nil when it does something else.
    var question: Place.Question? {
        if case .tap(.settings(let question)) = self { question } else { nil }
    }
}
