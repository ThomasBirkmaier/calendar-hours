import HoursScreen
import SwiftUI

/// Draws a form of straight pieces, filled or as a line.
struct OutlinePainter {
    /// The pieces.
    let outline: Mark.Outline

    /// Draws the form.
    func paint(_ color: Color, in context: GraphicsContext) {
        let path = Path { path in
            path.addLines(outline.points.map(CGPoint.init))
            if outline.isClosed { path.closeSubpath() }
        }
        if let width = outline.width {
            context.stroke(path, with: .color(color), lineWidth: width)
        } else {
            context.fill(path, with: .color(color))
        }
    }
}
