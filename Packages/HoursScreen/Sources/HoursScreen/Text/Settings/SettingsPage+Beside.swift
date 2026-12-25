extension SettingsPage {
    /// Creates the page of the settings in a window of their own, or nil while it is closed.
    init?(
        beside place: Place,
        _ settings: ShownSettings,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        guard case .settings(let question) = place.beside else { return nil }
        self.init(settings, question, facts, formats)
    }
}
