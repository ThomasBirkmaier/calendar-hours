import HoursScreen

extension SettingsPage {
    /// The place of the sentence whose question is open, from the top to the bottom, or nil.
    var openPlace: Int? { sentences.firstIndex { $0.openWord != nil } }

    /// What a tap on the open word does, which closes its question, or nil.
    var closing: Tap? {
        sentences.lazy.compactMap(\.openWord).first.map { .step($0.step) }
    }
}
