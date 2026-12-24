import HoursScreen
import SwiftUI

/// Draws a dot or a ring.
struct DotPainter {
    /// The dot.
    let dot: Mark.Dot

    /// Draws the dot.
    func paint(_ color: Color, in context: GraphicsContext) {
        let space = CGRect(origin: CGPoint(dot.middle), size: .zero)
            .insetBy(dx: -dot.radius, dy: -dot.radius)
        let circle = Path(ellipseIn: space)
        if let outline = dot.outline {
            context.stroke(circle, with: .color(color), lineWidth: outline)
        } else {
            context.fill(circle, with: .color(color))
        }
    }
}
