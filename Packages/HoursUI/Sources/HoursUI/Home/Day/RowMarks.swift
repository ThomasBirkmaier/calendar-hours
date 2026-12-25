import HoursScreen
import SwiftUI

/// Draws the events in the row of a day once more, on the sheet that covers it.
///
/// The hours and the lines between the days stay below the sheet.
struct RowMarks: View {
    /// The marks of the week.
    let marks: [Mark]
    /// The row.
    let box: CGRect
    @Environment(\.palette)
    private var palette

    var body: some View {
        Canvas { context, size in
            context.clip(to: Path(CGRect(origin: .zero, size: size)))
            context.translateBy(x: -box.minX, y: -box.minY)
            MarkPainter(palette: palette)
                .paint(marks.filter { ![.line, .edge].contains($0.tone) }, in: context)
        }
    }
}
