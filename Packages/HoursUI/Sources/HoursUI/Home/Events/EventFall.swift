import SwiftUI

/// Lets a row of the events fall into its place while they open, and go back while they close.
struct EventFall: ViewModifier {
    /// How much is seen of the row, from 0 to 1.
    let strength: Double

    func body(content: Content) -> some View {
        content
            .offset(y: (strength - 1) * Falling.way)
            .opacity(strength)
    }
}
