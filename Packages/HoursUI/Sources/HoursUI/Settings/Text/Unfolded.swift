import SwiftUI

/// Gives a view only a part of its height, so that what stands below it moves while it unfolds.
struct Unfolded: Layout {
    /// How far the view has unfolded, from 0 to 1.
    var part: Double
    /// The height on the way from an earlier one to that of the view, or nil for that of the view.
    var height: Double?

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(part, height ?? 0) }
        set {
            part = newValue.first
            if height != nil { height = newValue.second }
        }
    }

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        let whole = ProposedViewSize(width: proposal.width, height: nil)
        let sizes = subviews.map { $0.sizeThatFits(whole) }
        return CGSize(
            width: proposal.width ?? sizes.map(\.width).max() ?? 0,
            height: (height ?? sizes.map(\.height).max() ?? 0) * part,
        )
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        let whole = ProposedViewSize(width: bounds.width, height: nil)
        for view in subviews { view.place(at: bounds.origin, proposal: whole) }
    }
}
