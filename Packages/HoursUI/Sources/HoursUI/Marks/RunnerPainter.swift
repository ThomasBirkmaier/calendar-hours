import HoursScreen
import SwiftUI

/// Draws the weeks that are seen in the glass, and in front of it the months and the cursor.
struct RunnerPainter {
    /// The colours.
    let palette: TonePalette

    /// Draws them in front of the sheet that the strip has there.
    func paint(_ runner: Runner, in context: GraphicsContext) {
        let painter = MarkPainter(palette: palette)
        let glass = RoundedRectangle(cornerRadius: runner.radius, style: .circular)
        // An open mark takes away weeks in the glass, but not the sheet below them.
        context.drawLayer { layer in
            layer.clip(to: glass.path(in: CGRect(runner.box)))
            painter.paint(runner.marks, in: layer)
            layer.clip(to: Path(CGRect(runner.labelBox)))
            painter.paint(runner.labels, in: layer)
        }
        let months = runner.months.map(\.name) + runner.months.compactMap(\.figure)
        painter.paint(months + runner.cursor, in: context)
    }
}
