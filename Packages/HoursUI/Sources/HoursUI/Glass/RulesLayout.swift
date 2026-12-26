import SwiftUI

/// Sets rules one below the other, each on the middle of its row.
///
/// Rules with more lines than usual lie further apart, so that a gap always tells where the next
/// one begins.
struct RulesLayout: Layout {
    /// The height of a row with a short rule, in points.
    let row: Double
    /// The least that stays free between two rules.
    let gap: Double

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        let sizes = sizes(of: subviews, in: proposal.width)
        return CGSize(width: sizes.map(\.width).max() ?? 0, height: places(of: sizes).height)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        let middles = places(of: sizes(of: subviews, in: bounds.width)).middles
        for (rule, middle) in zip(subviews, middles) {
            rule.place(
                at: CGPoint(x: bounds.minX, y: bounds.minY + middle),
                anchor: .leading,
                proposal: ProposedViewSize(width: bounds.width, height: nil),
            )
        }
    }

    private func sizes(of rules: Subviews, in width: CGFloat?) -> [CGSize] {
        rules.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
    }

    /// Returns where the middle of each rule lies, and how high all of them are.
    private func places(of sizes: [CGSize]) -> (middles: [Double], height: Double) {
        guard let first = sizes.first, let last = sizes.last else { return ([], 0) }
        var middles = [max(row, first.height).half]
        for (above, below) in zip(sizes, sizes.dropFirst()) {
            let rows = (max(row, above.height) + max(row, below.height)).half
            let rules = (above.height + below.height).half + gap
            middles.append((middles.last ?? 0) + max(rows, rules))
        }
        return (middles, (middles.last ?? 0) + max(row, last.height).half)
    }
}
