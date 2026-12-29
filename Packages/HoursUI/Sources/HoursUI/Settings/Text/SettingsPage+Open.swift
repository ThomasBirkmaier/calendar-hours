import HoursScreen

extension SettingsPage {
    /// The place of the sentence whose question is open, from the top to the bottom, or nil.
    var openPlace: Int? { sentences.firstIndex { $0.openWord != nil } }

    /// Returns whether a sentence steps back, because a question is open behind another one.
    ///
    /// - Parameter place: The place of the sentence, from the top to the bottom.
    /// - Returns: The answer, also when the open one stands in another column.
    func isResting(_ place: Int) -> Bool { closing != nil && openPlace != place }
}
