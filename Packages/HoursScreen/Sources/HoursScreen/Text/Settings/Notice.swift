import HoursCore

/// What the app says although the figures are there.
///
/// What is missing for a figure is no notice but its cause.
public enum Notice: Hashable, Sendable, Identifiable {
    /// The last change of a setting has not reached the memory of the device.
    case notStored
    /// A later version of the app has stored a setting that this version cannot read.
    case updateNeeded
    /// There are holidays, but nobody has said yet which of them are off.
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

    /// The same in few letters, for the toolbar of a narrow window.
    ///
    /// VoiceOver speaks all of it.
    var shortWords: TapText {
        let text =
            switch self {
            case .notStored: Wording.ShortNotices.notStored
            case .updateNeeded: Wording.ShortNotices.updateNeeded
            case .holidaysOpen: Wording.ShortNotices.holidaysOpen
            }
        return TapText(text: text, spoken: words.spoken, tap: words.tap)
    }

    /// Looks for all that has to be said.
    ///
    /// - Parameters:
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - isAsked: Whether the settings on show ask for the holidays themselves.
    /// - Returns: The notices that apply, the question last, where the thumb is.
    static func all(
        _ settings: ShownSettings,
        _ facts: Facts,
        isAsked: Bool,
    ) -> [Self] {
        [
            settings.isStored ? nil : .notStored,
            settings.document.hasUnreadableChoice ? .updateNeeded : nil,
            !isAsked && facts.asksForHolidays(by: settings.document) ? .holidaysOpen : nil,
        ]
        .compactMap(\.self)
    }
}
