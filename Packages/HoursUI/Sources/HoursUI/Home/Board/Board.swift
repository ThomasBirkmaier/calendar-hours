import SwiftUI

/// Puts each of its views where the view asks for, in points from its upper left corner.
///
/// It takes all the space that it gets. A view that asks for no place is not seen.
struct Board: Layout {
    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews _: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        proposal.replacingUnspecifiedDimensions(by: .zero)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        for subview in subviews {
            switch subview[BoardPlaceKey.self] {
            case .box(let box):
                let corner = CGPoint(x: bounds.minX + box.minX, y: bounds.minY + box.minY)
                subview.place(at: corner, proposal: ProposedViewSize(box.size))
            case .text(let place):
                let space = ProposedViewSize(width: place.width, height: nil)
                let size = subview.dimensions(in: space)
                let corner = CGPoint(
                    x: bounds.minX + place.left(of: size.width),
                    y: bounds.minY + place.foot - size[.firstTextBaseline],
                )
                subview.place(at: corner, proposal: space)
            case nil: subview.place(at: bounds.origin, proposal: .zero)
            }
        }
    }
}
