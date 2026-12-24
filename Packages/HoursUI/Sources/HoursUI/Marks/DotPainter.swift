import HoursScreen
import SwiftUI

/// Draws a dot or a ring.
struct DotPainter {
    private let middle: Spot
    private let radius: Double
    private let outline: Double?

    /// Creates the painter of a dot, or nil for another form.
    init?(_ form: Mark.Form) {
        guard case .dot(let middle, _, _) = form, case .dot(_, let radius, _) = form,
            case .dot(_, _, let outline) = form
        else { return nil }
        self.middle = middle
        self.radius = radius
        self.outline = outline
    }

    /// Draws the dot.
    func paint(_ color: Color, in context: GraphicsContext) {
        let frame = CGRect(origin: CGPoint(middle), size: .zero).insetBy(dx: -radius, dy: -radius)
        let circle = Path(ellipseIn: frame)
        if let outline {
            context.stroke(circle, with: .color(color), lineWidth: outline)
        } else {
            context.fill(circle, with: .color(color))
        }
    }
}
