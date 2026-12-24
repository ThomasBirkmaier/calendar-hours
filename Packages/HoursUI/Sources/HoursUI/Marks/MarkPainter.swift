import HoursScreen
import SwiftUI

/// Draws marks where the picture has put them.
struct MarkPainter {
    /// The colours.
    let palette: TonePalette

    /// Draws marks on top of one another, the first one at the back.
    ///
    /// The context has to be that of a canvas or of a layer of its own, because an open mark takes
    /// away everything that was drawn in it before.
    func paint(_ marks: [Mark], in context: GraphicsContext) {
        for mark in marks {
            var layer = context
            layer.opacity = mark.opacity
            if mark.tone == .open { layer.blendMode = .destinationOut }
            paint(mark.form, with: palette.color(of: mark), in: layer)
        }
    }

    private func paint(_ form: Mark.Form, with color: Color, in context: GraphicsContext) {
        switch form {
        case .block(let block): BlockPainter(block: block).paint(color, in: context)
        case .line(let line): LinePainter(line: line).paint(color, in: context)
        case .dot(let dot): DotPainter(dot: dot).paint(color, in: context)
        case .frame(let frame): FramePainter(frame: frame).paint(color, in: context)
        case .fade(let fade): FadePainter(fade: fade).paint(color, in: context)
        case .outline(let outline): OutlinePainter(outline: outline).paint(color, in: context)
        case .label(let label): LabelPainter(label: label).paint(color, in: context)
        }
    }
}
