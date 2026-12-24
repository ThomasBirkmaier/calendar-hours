public import HoursCore

/// What the settings say: one text, whose words open the questions behind them.
///
/// It tells of the settings and not of the reading, because a changed setting is on show at once.
public struct SettingsPage: Hashable, Sendable {
    /// The sentences from the top to the bottom.
    public let sentences: [SettingsSentence]
    /// The word on the button that closes the settings.
    public let done: String

    /// Creates the page.
    ///
    /// - Parameters:
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers and dates.
    public init(_ settings: SettingsDocument, _ facts: Facts, _ formats: Formats) {
        sentences = [
            .work(settings, facts, formats),
            .vacation(settings, facts, formats),
            .holidays(settings, facts, formats),
            .sickness(settings, formats),
            .commute(settings, formats),
            .target(settings, facts.moment.today, formats),
            .goal(settings, formats),
        ]
        done = Wording.Settings.done
    }
}
