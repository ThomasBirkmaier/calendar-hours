import HoursScreen
import SwiftUI

/// The title of an event on the sheet of a day with what stands behind it, or the words about the
/// day.
struct SheetTitle: View {
    /// Its parts.
    let runs: [TextRun]
    /// From one of its lines to the next one, in points.
    let line: Double
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    private var size: Double { HomeDesign.Size.note * scale }

    var body: some View {
        Text(runs.reduce(into: AttributedString()) { $0 += written($1) })
            .modifier(LineHeight(size: size, line: line / size))
    }

    /// Returns a part of the title: that of an event is strong, and everything else is not.
    private func written(_ run: TextRun) -> AttributedString {
        var text = AttributedString(run.text)
        text.font = .system(size: size, weight: Font.Weight(run.weight)).monospacedDigit()
        text.foregroundColor = palette.color(of: run.weight == .regular ? .soft : .ink)
        text.kern = run.kern
        return text
    }
}
