import HoursScreen

extension RowWatch {
    /// Returns the titles that have to be there now, each in its place.
    ///
    /// - Parameters:
    ///   - events: All titles.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    /// - Returns: Those near what is seen, and near the beginnings of the ways that are not over.
    func titles(of events: OpenEvents, text: Double, _ widths: TextWidths) -> MadeTitles {
        MadeTitles(of: events, near: places, from: start, text: text, widths)
    }
}
