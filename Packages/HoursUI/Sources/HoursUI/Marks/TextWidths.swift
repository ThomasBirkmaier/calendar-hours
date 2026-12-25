import HoursScreen

/// Measures the texts of the picture and keeps their widths.
///
/// Each frame asks for the same few texts, and to measure one takes longer than to look it up.
@MainActor
final class TextWidths {
    /// A text and how it is written.
    private struct Writing: Hashable {
        let text: String
        let style: HoursScreen.TextStyle
    }

    private var widths: [Writing: Double] = [:]

    /// Returns the width of a text on one line.
    func width(of text: String, in style: HoursScreen.TextStyle) -> Double {
        let writing = Writing(text: text, style: style)
        if let width = widths[writing] { return width }
        let width = style.width(of: text)
        widths[writing] = width
        return width
    }

    deinit {
        // Nothing has to be given back.
    }
}
