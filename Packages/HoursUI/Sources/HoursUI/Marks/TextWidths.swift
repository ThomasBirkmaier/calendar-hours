import HoursScreen

/// Measures the texts of the picture and keeps their widths and their lines.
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

    /// A text that wraps in a space.
    private struct Paragraph: Hashable {
        let runs: [TextRun]
        let size: Double
        let space: Double
    }

    private var widths: [Writing: Double] = [:]
    private var lines: [Paragraph: Int] = [:]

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

    /// Returns how many lines a regular text of a size takes in a space of a width, at least one.
    func lines(of text: String, size: Double, in space: Double) -> Int {
        lines(of: [TextRun(text: text, weight: .regular, kern: 0)], size: size, in: space)
    }

    /// Returns how many lines a text of a size takes in a space of a width, at least one.
    func lines(of runs: [TextRun], size: Double, in space: Double) -> Int {
        let paragraph = Paragraph(runs: runs, size: size, space: space)
        if let count = lines[paragraph] { return count }
        let width = runs.reduce(0) { sum, run in
            sum + width(of: run.text, size: size, weight: run.weight)
                + Double(run.text.count) * run.kern
        }
        let isBroken = runs.contains { $0.text.contains(where: \.isNewline) }
        let count =
            width <= space && !isBroken ? 1 : SystemFont.lines(of: runs, size: size, in: space)
        lines[paragraph] = count
        return count
    }

    deinit {
        // Nothing has to be given back.
    }
}
