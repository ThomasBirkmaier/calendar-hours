import HoursScreen

extension HomeFigures {
    /// What the settings say, or nil while they are closed.
    var settingsPage: SettingsPage? {
        if case .settings(let page) = opened { page } else { nil }
    }
}
