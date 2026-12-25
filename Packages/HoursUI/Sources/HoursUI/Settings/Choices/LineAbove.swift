import SwiftUI

/// Draws a hairline along the upper edge of a view.
struct LineAbove: ViewModifier {
    /// Whether there is a line.
    let isThere: Bool

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if isThere { ListLine() }
        }
    }
}
