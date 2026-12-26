import HoursScreen
import SwiftUI

/// Draws the days of the week, as a line or in their rows, and the frames of what is open.
///
/// It is a canvas of its own, because open marks take away what lies behind them. The frames come
/// last and lie on the hairlines between the rows.
struct WeekMarks: View {
    /// How far a frame can reach behind the title bar of a window.
    static let aboveWindow = 8.0

    /// The marks of the week, the first one at the back.
    let marks: [Mark]
    /// The line between two leaves, and those around the figures that are open.
    let frames: [Mark]
    /// How far it begins above the picture.
    let head: Double
    /// Measures the drawing, or nil.
    let meter: StripMeter?
    @Environment(\.palette)
    private var palette

    var body: some View {
        MeasuredCanvas(meter: meter) { canvas in
            var context = canvas
            context.translateBy(x: 0, y: head)
            let painter = MarkPainter(palette: palette)
            painter.paint(marks, in: context)
            painter.paint(frames, in: context)
        }
    }
}
