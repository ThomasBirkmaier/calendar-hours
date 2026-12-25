import SwiftUI

/// Sets its views beside one another like the words of a text, in as many lines as they need.
struct WrappingLayout: Layout {
    /// A line of views with its height above and below the foot of the texts.
    private struct Line {
        var places: [(index: Int, left: Double)] = []
        var rise = 0.0
        var fall = 0.0
        var width = 0.0
    }

    /// Between two views in a line, in points.
    let space: Double

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        let lines = lines(of: subviews, in: proposal.width ?? .infinity)
        let height = lines.reduce(0) { $0 + $1.rise + $1.fall }
        let widest = lines.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? widest, height: height)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        var top = bounds.minY
        for line in lines(of: subviews, in: bounds.width) {
            let foot = top + line.rise
            for place in line.places {
                let view = subviews[place.index]
                let size = view.dimensions(in: space(of: bounds.width))
                view.place(
                    at: CGPoint(x: bounds.minX + place.left, y: foot - size[.firstTextBaseline]),
                    proposal: space(of: bounds.width),
                )
            }
            top = foot + line.fall
        }
    }

    /// Returns the most room for a view, so that a long word wraps in itself.
    private func space(of width: Double) -> ProposedViewSize {
        ProposedViewSize(width: width, height: nil)
    }

    private func lines(of views: Subviews, in width: Double) -> [Line] {
        var (lines, right) = ([Line()], 0.0)
        for (index, view) in views.enumerated() {
            let size = view.dimensions(in: space(of: width))
            let start = right > 0 ? right + space : 0
            let fits = start + size.width <= width || right <= 0
            if !fits { lines.append(Line()) }
            let left = fits ? start : 0
            let last = lines.count - 1
            lines[last].places.append((index, left))
            let foot = size[.firstTextBaseline]
            lines[last].rise = max(lines[last].rise, foot)
            lines[last].fall = max(lines[last].fall, size.height - foot)
            right = left + size.width
            lines[last].width = right
        }
        return lines
    }
}
