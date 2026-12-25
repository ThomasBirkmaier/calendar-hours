import HoursScreen

extension ChoiceState {
    /// Returns what stands behind the name of a choice: whether the app suggests it, and what
    /// speaks for it.
    func words(_ evidence: SpokenText?) -> String {
        [mark, evidence?.text].compactMap(\.self).joined(separator: ", ")
    }
}
