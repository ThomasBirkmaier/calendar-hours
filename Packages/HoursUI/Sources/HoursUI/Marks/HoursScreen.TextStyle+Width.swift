import HoursScreen

extension HoursScreen.TextStyle {
    /// Returns the width of a text that is written like this on one line.
    func width(of text: String) -> Double {
        SystemFont.width(of: text, size: size, weight: weight)
    }
}
