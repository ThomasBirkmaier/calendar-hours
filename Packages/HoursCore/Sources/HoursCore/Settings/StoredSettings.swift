/// The form in which settings are stored and sent to other devices.
///
/// Later versions may add kinds of settings, but no fields: this version would lose them.
struct StoredSettings: Codable {
    /// One setting with its choice.
    struct Entry: Codable {
        /// The setting.
        let key: SettingKey
        /// What the user chose for it.
        let choice: Choice

        init(_ key: SettingKey, _ choice: Choice) {
            self.key = key
            self.choice = choice
        }
    }

    /// All settings that were ever changed.
    let choices: [Entry]
}
