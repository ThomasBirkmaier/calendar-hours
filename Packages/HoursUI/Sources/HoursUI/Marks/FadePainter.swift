import HoursScreen
import SwiftUI

/// Draws a box that thins out from one side to the other.
struct FadePainter {
    private let box: CGRect
    private let full: Double
    private let empty: Double

    /// Creates the painter of a fade, or nil for another form.
    init?(_ form: Mark.Form) {
        guard case .fade(let box, _, _) = form, case .fade(_, let full, _) = form,
            case .fade(_, _, let empty) = form
        else { return nil }
        self.box = CGRect(box)
        self.full = full
        self.empty = empty
    }

    /// Draws the box.
    func paint(_ color: Color, in context: GraphicsContext) {
        let shading = GraphicsContext.Shading.linearGradient(
            Gradient(colors: [color, color.opacity(0)]),
            startPoint: CGPoint(x: full, y: box.midY),
            endPoint: CGPoint(x: empty, y: box.midY),
        )
        context.fill(Path(box), with: shading)
    }
}
