/// Tells how wide texts are.
///
/// Only the view knows the font. So it hands over the widths, and all that follows from them is
/// decided here.
struct Ruler {
    /// How much larger than by default the device shows text.
    let text: Double
    /// Returns the width of a text on one line.
    let width: (String, TextStyle) -> Double

    /// Returns a text with its width.
    func measured(_ text: String, _ style: TextStyle) -> MeasuredText {
        MeasuredText(text: text, width: width(text, style.grown(by: self.text)))
    }

    /// Returns the first of ever shorter forms of a text that has a place, or nil when all are too
    /// long.
    func first(of forms: [String], _ style: TextStyle, in room: Double) -> MeasuredText? {
        forms.lazy.map { measured($0, style) }.first { $0.width <= room }
    }
}
