import HoursCore

/// What the app says although the figures are there.
///
/// What is missing for a figure is no notice but its cause.
public enum Notice: Hashable, Sendable {
    /// The last change of a setting has not reached the memory of the device.
    case notStored
    /// A later version of the app has stored a setting that this version cannot read.
    case updateNeeded
    /// There is a holiday calendar, but nobody has said yet which of its days are off.
    case holidaysOpen

    /// What is said.
    public var text: String {
        switch self {
        case .notStored: Wording.Notices.notStored
        case .updateNeeded: Wording.Notices.updateNeeded
        case .holidaysOpen: Wording.Notices.holidaysOpen
        }
    }

    /// The button, or nil when there is nothing to do on this screen.
    public var button: TapText? {
        self == .holidaysOpen
            ? TapText(Wording.Causes.choose, .step(.tap(.settings(.titles(.holidays))))) : nil
    }

    /// Chooses the one notice that is told now.
    ///
    /// The need for an update comes last, because it can stay for a long time and would hide the
    /// question that has an answer.
    ///
    /// - Parameters:
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - isInSettings: Whether it stands in the settings, which ask for the holidays themselves.
    /// - Returns: The notice, or nil when there is nothing to say.
    static func current(
        _ settings: ShownSettings,
        _ facts: Facts,
        isInSettings: Bool,
    ) -> Self? {
        guard settings.isStored else { return .notStored }
        let rules = facts.rules(by: settings.document).content
        if !isInSettings, rules?.needsHolidays == true { return .holidaysOpen }
        return settings.document.hasUnreadableChoice ? .updateNeeded : nil
    }
}
