import HoursScreen
import SwiftUI

/// Draws the days of the week, as a line or in their rows, and the frames of what is open.
///
/// It is a canvas of its own, because open marks take away what lies behind them. The frames come
/// last and lie on the hairlines between the rows.
struct WeekMarks: View {
    /// The marks of the week, the first one at the back.
    let marks: [Mark]
    /// The lines around the figures that are open.
    let frames: [Mark]
    /// Measures the drawing, or nil.
    let meter: StripMeter?
    @Environment(\.palette)
    private var palette

    var body: some View {
        MeasuredCanvas(meter: meter) { context in
            let painter = MarkPainter(palette: palette)
            painter.paint(marks, in: context)
            painter.paint(frames, in: context)
        }
    }
}
