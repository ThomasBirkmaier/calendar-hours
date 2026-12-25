import SwiftUI

/// Shows its second view and is as wide as its first one would like to be.
///
/// So the space for a line of figures does not depend on the figures of the moment.
struct WidestLayout: Layout {
    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        proposal.replacingUnspecifiedDimensions(
            by: subviews.first?.sizeThatFits(.unspecified) ?? .zero
        )
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        for (index, subview) in subviews.enumerated() {
            subview.place(
                at: bounds.origin,
                proposal: index == 0 ? .zero : ProposedViewSize(bounds.size),
            )
        }
    }
}
