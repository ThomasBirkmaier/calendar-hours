import HoursCore

/// What the home screen says although the figures are there.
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

    /// Looks for all that has to be said.
    ///
    /// - Parameters:
    ///   - settings: What is set.
    ///   - isInSettings: Whether the settings are open, which ask for the holidays themselves.
    ///   - facts: What is known.
    /// - Returns: The notices that apply, the most urgent one first.
    static func all(
        _ settings: ShownSettings,
        isInSettings: Bool,
        _ facts: Facts,
    ) -> [Self] {
        let rules = facts.rules(by: settings.document).content
        let asksForHolidays = !isInSettings && rules?.needsHolidays == true
        return [
            settings.isStored ? nil : .notStored,
            settings.document.hasUnreadableChoice ? .updateNeeded : nil,
            asksForHolidays ? .holidaysOpen : nil,
        ]
        .compactMap(\.self)
    }
}
