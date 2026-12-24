import HoursScreen
import SwiftUI

/// Draws the weeks that are read through the runner, above its glass.
struct RunnerPainter {
    /// How much of the rim no text comes into, because letters cannot be bent.
    private static let plainRim = 0.6

    /// The glass.
    let runner: Runner
    /// The colours.
    let palette: TonePalette
    /// Whether the glass bends what lies below its rim.
    let isBent: Bool

    /// Draws the marks of which a part lies within the runner, the first one at the back.
    func paint(_ marks: [Mark], in context: GraphicsContext) {
        var body = context
        body.clip(to: runner.shape)
        var texts = body
        if isBent {
            texts.clip(to: Path(runner.box.insetBy(dx: runner.rim * Self.plainRim, dy: 0)))
        }
        let bend = isBent ? RunnerBend(runner) : nil
        let painter = MarkPainter(palette: palette, bend: bend)
        for mark in marks where mark.form.frame.intersects(runner.box) {
            painter.paint([mark], in: mark.form.isText ? texts : body)
        }
    }
}
