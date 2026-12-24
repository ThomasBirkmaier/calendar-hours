import HoursCore

/// What stands on the home screen because the person has opened it.
public enum OpenedPage: Hashable, Sendable {
    /// What the open figure is made of.
    case breakdown(Breakdown)
    /// The settings, above the figures.
    case settings(SettingsPage)
    /// The rules by which the app counts.
    case rules(RulesPage)

    /// Creates what is open, or nil for the list of the other calendars, which stands in their own
    /// place.
    init?(
        _ open: Place.Open,
        at day: Day,
        _ settings: ShownSettings,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        switch open {
        case .settings(let question):
            self = .settings(SettingsPage(settings, question, facts, formats))
        case .rules: self = .rules(RulesPage())
        case .others: return nil
        case .hours, .attendance, .remaining, .other:
            guard let breakdown = Breakdown(of: open, at: day, facts, formats) else { return nil }
            self = .breakdown(breakdown)
        }
    }
}
