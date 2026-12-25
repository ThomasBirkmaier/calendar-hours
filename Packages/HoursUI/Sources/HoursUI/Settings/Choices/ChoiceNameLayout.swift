import CoreGraphics
import SwiftUI

/// Sets a name on the middle of a row, or a little higher with notes below it.
///
/// The first note fits into the row. Further lines and notes make the row higher and leave the
/// name where it is.
struct ChoiceNameLayout: Layout {
    private typealias Design = ChoiceDesign.Name

    /// The height of a row whose name has one line, in points.
    let row: Double
    /// How much larger than by default the device shows text.
    let scale: Double

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        let sizes = subviews.map { $0.dimensions(in: space(proposal.width)) }
        let further = sizes.map(self.further).reduce(0, +)
        let notes = Double(max(sizes.dropFirst().count - 1, 0)) * Design.note * scale
        return CGSize(width: sizes.map(\.width).max() ?? 0, height: row + further + notes)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        let lower = subviews.count > 1 ? Design.above : Design.alone
        var foot = bounds.minY + row.half + lower * scale
        for text in subviews {
            let size = text.dimensions(in: space(bounds.width))
            text.place(
                at: CGPoint(x: bounds.minX, y: foot - size[.firstTextBaseline]),
                proposal: space(bounds.width),
            )
            foot += further(size) + Design.note * scale
        }
    }

    /// Returns what the lines behind the first one take.
    private func further(_ size: ViewDimensions) -> Double {
        size[.lastTextBaseline] - size[.firstTextBaseline]
    }

    private func space(_ width: CGFloat?) -> ProposedViewSize {
        ProposedViewSize(width: width, height: nil)
    }
}
