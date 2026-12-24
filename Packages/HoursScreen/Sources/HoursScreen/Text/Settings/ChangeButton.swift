/// A button that changes a setting.
public struct ChangeButton: Hashable, Sendable {
    /// The words on the button, or what VoiceOver speaks where it shows only a sign.
    public let title: String
    /// What a tap changes, or nil as long as there is nothing to change.
    public let change: SettingsChange?
}
