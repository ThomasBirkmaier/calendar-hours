import HoursScreen
import SwiftUI

/// Draws a day or an event as a rounded rectangle, filled or as an outline.
struct BlockPainter {
    /// How far the middle of an outline lies inside of the block, in points.
    private static let inset = 0.5

    private let box: Box
    private let radius: Double
    private let isFilled: Bool

    /// Creates the painter of a block, or nil for another form.
    init?(_ form: Mark.Form) {
        guard case .block(let box, _, _) = form, case .block(_, let radius, _) = form,
            case .block(_, _, let isFilled) = form
        else { return nil }
        self.box = box
        self.radius = radius
        self.isFilled = isFilled
    }

    /// Draws the block.
    ///
    /// An outline lies inside of the block, so both kinds have the same size. A block that is too
    /// small for an outline is filled, as nothing of its inside could be seen.
    func paint(_ color: Color, in context: GraphicsContext, through bend: RunnerBend?) {
        guard box.width > 0, box.height > 0 else { return }
        let shape = RoundedRectangle(cornerRadius: radius)
        let width = Self.inset + Self.inset
        let body = shape.path(in: CGRect(box))
        if isFilled || min(box.width, box.height) <= width + width {
            context.fill(bend?.outline(of: body) ?? body, with: .color(color))
        } else if let bend {
            // The rim would pull a line that lies further in away from the edge of a filled block.
            let edge = bend.outline(of: body)
            var inside = context
            inside.clip(to: edge)
            inside.stroke(edge, with: .color(color), lineWidth: width + width)
        } else {
            let line = shape.inset(by: Self.inset).path(in: CGRect(box))
            context.stroke(line, with: .color(color), lineWidth: width)
        }
    }
}
