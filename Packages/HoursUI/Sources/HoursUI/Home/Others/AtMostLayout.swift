import SwiftUI

/// Gives its view no more than a width, and takes only as much as the view needs.
struct AtMostLayout: Layout {
    /// The most width, in points.
    let width: Double

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        subviews.first?.sizeThatFits(space(proposal)) ?? .zero
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        subviews.first?.place(at: bounds.origin, proposal: space(proposal))
    }

    private func space(_ proposal: ProposedViewSize) -> ProposedViewSize {
        ProposedViewSize(width: min(proposal.width ?? width, width), height: proposal.height)
    }
}
