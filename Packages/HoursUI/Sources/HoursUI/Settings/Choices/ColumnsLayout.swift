import SwiftUI

/// Sets its views in rows from the left to the right, in columns of the same width.
struct ColumnsLayout: Layout {
    /// How many columns there are.
    let count: Int
    /// What stays free between two columns, in points.
    let gap: Double

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        let widest = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width = proposal.width ?? (widest + gap) * Double(count) - gap
        return CGSize(width: width, height: heights(of: subviews, in: width).reduce(0, +))
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        let heights = heights(of: subviews, in: bounds.width)
        let width = column(in: bounds.width)
        for (index, view) in subviews.enumerated() {
            let (row, place) = index.quotientAndRemainder(dividingBy: count)
            let corner = CGPoint(
                x: bounds.minX + Double(place) * (width + gap),
                y: bounds.minY + heights.prefix(row).reduce(0, +),
            )
            view.place(
                at: corner,
                proposal: ProposedViewSize(width: width, height: heights[row]),
            )
        }
    }

    private func column(in width: Double) -> Double {
        max((width - gap * Double(count - 1)) / Double(count), 0)
    }

    /// Returns the height of each row, which is that of its highest view.
    private func heights(of views: Subviews, in width: Double) -> [Double] {
        let space = ProposedViewSize(width: column(in: width), height: nil)
        return stride(from: 0, to: views.count, by: count)
            .map { first in
                views[first..<min(first + count, views.count)]
                    .map { $0.sizeThatFits(space).height }
                    .max() ?? 0
            }
    }
}
