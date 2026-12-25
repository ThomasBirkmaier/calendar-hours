import HoursScreen
import SwiftUI

/// Draws the weeks that are seen in the glass, and in front of it the months and the cursor.
struct RunnerPainter {
    private static let border = 1.0
    private static let half = 0.5

    /// The colours.
    let palette: TonePalette
    /// Whether glass shows where the runner ends, so that it needs no border.
    let isGlass: Bool

    /// Draws them in front of the sheet that the strip has there.
    func paint(_ runner: Runner, in context: GraphicsContext) {
        let painter = MarkPainter(palette: palette)
        let form = RoundedRectangle(cornerRadius: runner.radius, style: .circular)
        let space = CGRect(runner.box)
        // An open mark takes away weeks in the glass, but not the sheet below them.
        context.drawLayer { layer in
            layer.clip(to: form.path(in: space))
            painter.paint(runner.marks, in: layer)
            layer.clip(to: Path(CGRect(runner.labelBox)))
            painter.paint(runner.labels, in: layer)
        }
        if !isGlass {
            // Weeks that go on beside the runner would hide a border below them.
            context.stroke(
                form.inset(by: Self.border * Self.half).path(in: space),
                with: .color(palette.color(of: .soft)),
                lineWidth: Self.border,
            )
        }
        let months = runner.months.map(\.name) + runner.months.compactMap(\.figure)
        painter.paint(months + runner.cursor, in: context)
    }
}
