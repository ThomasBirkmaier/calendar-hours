import HoursScreen
import SwiftUI

/// Gives a view in the list, which is as wide as the window, the width of the texts.
struct EventColumn: ViewModifier {
    /// The space of the events.
    let space: Box

    func body(content: Content) -> some View {
        content
            .frame(width: space.width)
            .padding(.leading, space.left)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
