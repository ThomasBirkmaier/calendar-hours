import HoursScreen
import SwiftUI

/// Draws a line between two points.
struct LinePainter {
    /// The line.
    let line: Mark.Line

    /// Draws the line.
    func paint(_ color: Color, in context: GraphicsContext) {
        let path = Path { path in
            path.move(to: CGPoint(line.start))
            path.addLine(to: CGPoint(line.end))
        }
        context.stroke(path, with: .color(color), lineWidth: line.width)
    }
}
