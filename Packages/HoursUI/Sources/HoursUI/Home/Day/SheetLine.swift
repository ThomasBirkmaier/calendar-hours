import HoursScreen

/// A text on the sheet of a day with the room that it takes there.
struct SheetLine: Equatable, Identifiable {
    /// What stands there.
    let text: SheetText
    /// The parts of its title.
    let runs: [TextRun]
    /// The width for the title, in points.
    let title: Double
    /// How many lines the title has.
    let lines: Int

    var id: Int { text.id }
}

extension SheetLine {
    /// Finds out how much room a text takes.
    ///
    /// - Parameters:
    ///   - text: The text.
    ///   - width: The width of the sheet for texts, in points.
    ///   - scale: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init(_ text: SheetText, in width: Double, scale: Double, _ widths: TextWidths) {
        let size = HomeDesign.Size.note * scale
        let times = text.times.map { times in
            widths.width(of: times, size: size, weight: .regular) + EventDesign.gap
        }
        self.text = text
        runs = text.runs(size: size, gap: SheetDesign.kind, widths)
        title = max(width - (times ?? 0), 0)
        lines = widths.lines(of: runs, size: size, in: title)
    }
}
