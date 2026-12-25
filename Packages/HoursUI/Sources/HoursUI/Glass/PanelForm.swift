import SwiftUI

/// Puts the texts of a panel on glass that has the form of the panel, or of the button from which
/// it comes.
struct PanelForm: ViewModifier {
    private typealias Design = GlassDesign.Panel

    /// Whether the panel is there, and neither comes nor goes.
    let isShown: Bool
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    /// How the texts come and go.
    ///
    /// They come once the glass is behind all of them, and go before it leaves them.
    private var change: Animation {
        if reducesMotion { return .crossing }
        return isShown
            ? .easeOut(duration: Design.comes).delay(Design.delay)
            : .linear(duration: Design.goes)
    }

    func body(content: Content) -> some View {
        content
            .opacity(isShown ? 1 : 0)
            .offset(y: isShown || reducesMotion ? 0 : Design.lower)
            .animation(change, value: isShown)
            .frame(maxWidth: Design.widest, alignment: .leading)
            .background { PanelGlass(isShown: isShown) }
            .opacity(isShown || !reducesMotion ? 1 : 0)
            .padding(.horizontal, Design.side)
    }
}
