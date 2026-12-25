import SwiftUI

/// Lets what stands behind a figure move with its width.
///
/// It gives way at once when the figure gets longer, so both never overlap. When the figure gets
/// shorter, it comes back with an animation.
struct Following: ViewModifier {
    /// The figure in front of it.
    let text: String
    /// How long it takes to come back.
    let seconds: Double
    @State
    private var last = ""

    func body(content: Content) -> some View {
        content
            // The state still has the figure before this one.
            .animation(text.count < last.count ? .calm(seconds) : nil, value: text)
            .onChange(of: text, initial: true) { last = $1 }
    }
}
