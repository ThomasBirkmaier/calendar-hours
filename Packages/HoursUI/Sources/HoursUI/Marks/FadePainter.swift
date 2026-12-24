import HoursScreen
import SwiftUI

/// Draws a box that thins out from one side to the other.
struct FadePainter {
    /// The box.
    let fade: Mark.Fade

    /// Draws the box.
    func paint(_ color: Color, in context: GraphicsContext) {
        let box = CGRect(fade.box)
        let shading = GraphicsContext.Shading.linearGradient(
            Gradient(colors: [color, color.opacity(0)]),
            startPoint: CGPoint(x: fade.full, y: box.midY),
            endPoint: CGPoint(x: fade.empty, y: box.midY),
        )
        context.fill(Path(box), with: shading)
    }
}
