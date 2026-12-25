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
            if let place = subview[BoardPlaceKey.self] {
                place.put(subview, on: bounds)
            } else {
                subview.place(at: bounds.origin, proposal: .zero)
            }
        }
    }
}
