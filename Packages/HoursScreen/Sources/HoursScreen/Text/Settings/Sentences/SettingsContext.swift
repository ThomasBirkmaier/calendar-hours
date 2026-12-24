import HoursCore

/// What the sentences of the settings are made from.
struct SettingsContext {
    /// What is set, or what the app proposes.
    let settings: SettingsDocument
    /// The question that is open, or nil.
    let question: Place.Question?
    /// What is known.
    let facts: Facts
    /// How the device writes numbers, dates and times.
    let formats: Formats
}
