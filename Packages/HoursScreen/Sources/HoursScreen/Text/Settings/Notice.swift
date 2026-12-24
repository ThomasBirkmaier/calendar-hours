public import HoursCore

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

    /// The words on the button, or nil when there is nothing to do on this screen.
    public var button: String? {
        step == nil ? nil : Wording.Causes.choose
    }

    /// What a tap on the button does.
    public var step: Step? {
        self == .holidaysOpen ? .tap(.settings(.titles(.holidays))) : nil
    }

    /// Looks for all that has to be said.
    ///
    /// - Parameters:
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - isStored: Whether the device has kept the last change of a setting.
    /// - Returns: The notices that apply, the most urgent one first.
    public static func all(
        _ settings: SettingsDocument,
        _ facts: Facts,
        isStored: Bool,
    ) -> [Self] {
        let needsHolidays = facts.rules(by: settings).content?.needsHolidays == true
        return [
            isStored ? nil : .notStored,
            settings.hasUnreadableChoice ? .updateNeeded : nil,
            needsHolidays ? .holidaysOpen : nil,
        ]
        .compactMap(\.self)
    }
}
