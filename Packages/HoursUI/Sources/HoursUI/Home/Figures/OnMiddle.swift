import SwiftUI

/// Stands a text of 15 points in a row so that its foot lies 5 below the middle of the row.
struct OnMiddle: ViewModifier {
    /// From the middle to the foot of the text.
    nonisolated static let foot = 5.0

    /// How large the letters beside it are, as a part of those for a finger.
    private(set) var letters = 1.0
    @Environment(\.textScale)
    private var scale

    func body(content: Content) -> some View {
        let lower = Self.foot * letters * scale
        content.alignmentGuide(VerticalAlignment.center) { $0[.firstTextBaseline] - lower }
    }
}
