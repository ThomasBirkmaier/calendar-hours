import SwiftUI

/// Lets something that is only drawn come and go slowly.
///
/// Figures and words switch at once instead, because someone still reads a figure that fades.
struct Fading<Value, Content: View>: View {
    /// What there is to draw, or nil when there is nothing.
    let value: Value?
    /// Whether it comes and goes at once, because it moves out of sight instead.
    let isInstant: Bool
    /// Returns the drawing.
    @ViewBuilder
    let content: (Value) -> Content

    var body: some View {
        ZStack {
            if let value { content(value).transition(.opacity) }
        }
        .animation(isInstant ? nil : .calm(Springs.sign), value: value == nil)
    }
}
