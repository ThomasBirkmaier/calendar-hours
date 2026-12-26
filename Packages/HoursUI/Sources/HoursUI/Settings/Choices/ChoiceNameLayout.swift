import CoreGraphics
import SwiftUI

/// Sets a name on the middle of a row, or a little higher with notes below it.
///
/// A first note at the usual distance fits into the row. One that stands lower, further notes and
/// further lines make the row higher and leave the name where it is.
struct ChoiceNameLayout: Layout {
    private typealias Design = ChoiceDesign.Name

    /// How far the foot of a text lies below that of the text above it, for text of the usual size.
    struct Below: LayoutValueKey {
        static let defaultValue = ChoiceDesign.Name.note
    }

    /// The height of a row whose name has one line, in points.
    let row: Double
    /// How much larger than by default for a finger the letters are.
    let scale: Double

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) -> CGSize {
        let sizes = subviews.map { $0.dimensions(in: space(proposal.width)) }
        let further = sizes.map(self.further).reduce(0, +)
        let notes = subviews.dropFirst().reduce(0) { $0 + $1[Below.self] }
        let lower = max(notes - Design.note, 0) * scale
        return CGSize(width: sizes.map(\.width).max() ?? 0, height: row + further + lower)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout Void,
    ) {
        let lower = subviews.count > 1 ? Design.above : Design.alone
        var foot = bounds.minY + row.half + lower * scale
        for (index, text) in subviews.enumerated() {
            let size = text.dimensions(in: space(bounds.width))
            if index > 0 { foot += text[Below.self] * scale }
            text.place(
                at: CGPoint(x: bounds.minX, y: foot - size[.firstTextBaseline]),
                proposal: space(bounds.width),
            )
            foot += further(size)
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
