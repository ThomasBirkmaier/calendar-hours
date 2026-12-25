import HoursCore

/// What the app says although the figures are there.
///
/// What is missing for a figure is no notice but its cause.
public enum Notice: Hashable, Sendable, Identifiable {
    /// The last change of a setting has not reached the memory of the device.
    case notStored
    /// A later version of the app has stored a setting that this version cannot read.
    case updateNeeded
    /// There is a holiday calendar, but nobody has said yet which of its days are off.
    case holidaysOpen

    /// The notice itself, because each one stands there once.
    public var id: Self { self }

    /// What is said.
    ///
    /// A question is answered with a tap on it, and nothing else can be done here.
    public var words: TapText {
        switch self {
        case .notStored: TapText(Wording.Notices.notStored, nil)
        case .updateNeeded: TapText(Wording.Notices.updateNeeded, nil)
        case .holidaysOpen:
            TapText(
                Wording.Notices.holidaysOpen,
                .step(.tap(.settings(.titles(.holidays)))),
            )
        }
    }

    /// Looks for all that has to be said.
    ///
    /// - Parameters:
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - isInSettings: Whether it stands in the settings, which ask for the holidays themselves.
    /// - Returns: The notices that apply, the question last, where the thumb is.
    static func all(
        _ settings: ShownSettings,
        _ facts: Facts,
        isInSettings: Bool,
    ) -> [Self] {
        let rules = facts.rules(by: settings.document).content
        return [
            settings.isStored ? nil : .notStored,
            settings.document.hasUnreadableChoice ? .updateNeeded : nil,
            !isInSettings && rules?.needsHolidays == true ? .holidaysOpen : nil,
        ]
        .compactMap(\.self)
    }
}
