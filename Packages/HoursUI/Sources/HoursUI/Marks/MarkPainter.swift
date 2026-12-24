import HoursScreen
import SwiftUI

/// Draws marks where the picture has put them.
struct MarkPainter {
    /// The colours.
    let palette: TonePalette

    /// Draws marks on top of one another, the first one at the back.
    func paint(_ marks: [Mark], in context: GraphicsContext) {
        for mark in marks {
            var layer = context
            layer.opacity = mark.opacity
            paint(mark.form, with: palette.color(of: mark.tone), in: layer)
        }
    }

    private func paint(_ form: Mark.Form, with color: Color, in context: GraphicsContext) {
        switch form {
        case .block: BlockPainter(form)?.paint(color, in: context)
        case .line: LinePainter(form)?.paint(color, in: context)
        case .dot: DotPainter(form)?.paint(color, in: context)
        case .label(let label): LabelPainter(label: label).paint(color, in: context)
        }
    }
}
