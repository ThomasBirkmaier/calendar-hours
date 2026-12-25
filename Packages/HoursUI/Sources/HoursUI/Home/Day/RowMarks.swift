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
        // The marks lie on whole pixels of the screen, and the row does not begin on one.
        Canvas { context, _ in
            context.clip(to: Path(box))
            MarkPainter(palette: palette)
                .paint(marks.filter { ![.line, .edge].contains($0.tone) }, in: context)
        }
    }
}
