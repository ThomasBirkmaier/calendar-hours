import HoursScreen

/// Measures the texts of the picture and keeps their widths.
///
/// Each frame asks for the same few texts, and to measure one takes longer than to look it up.
@MainActor
final class TextWidths {
    /// A text and how it is written.
    private struct Writing: Hashable {
        let text: String
        let size: Double
        let weight: HoursScreen.TextStyle.Weight
    }

    private var widths: [Writing: Double] = [:]

    /// Returns the width of a text on one line.
    func width(of text: String, in style: HoursScreen.TextStyle) -> Double {
        width(of: text, size: style.size, weight: style.weight)
    }

    /// Returns the width of a text of a size and a weight on one line.
    func width(
        of text: String,
        size: Double,
        weight: HoursScreen.TextStyle.Weight,
    ) -> Double {
        let writing = Writing(text: text, size: size, weight: weight)
        if let width = widths[writing] { return width }
        let width = SystemFont.width(of: text, size: size, weight: weight)
        widths[writing] = width
        return width
    }

    deinit {
        // Nothing has to be given back.
    }
}
