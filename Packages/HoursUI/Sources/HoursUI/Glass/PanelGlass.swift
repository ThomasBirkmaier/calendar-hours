import SwiftUI

/// The glass behind the rules, which grows out of their button and goes back into it.
///
/// On a Mac, one glass of the system jumps to the form of another. So this one is a glass of its
/// own that begins with the place and the form of the button.
struct PanelGlass: View {
    private typealias Panel = GlassDesign.Panel

    /// Whether the panel is there, and neither comes nor goes.
    let isShown: Bool
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        GeometryReader { area in
            let isWhole = isShown || reducesMotion
            let corner = isWhole ? Panel.corner : GlassDesign.button.half
            Color.clear
                .frame(
                    width: isWhole ? area.size.width : GlassDesign.button,
                    height: isWhole ? area.size.height : GlassDesign.button,
                )
                .glassEffect(.regular, in: .rect(cornerRadius: corner, style: .circular))
                // It comes at once and in full strength, but with the same way out it would be gone
                // before it is back in the button.
                .glassEffectTransition(isShown || reducesMotion ? .materialize : .identity)
                .offset(
                    x: isWhole ? 0 : GlassDesign.side - Panel.side,
                    y: isWhole ? 0 : area.size.height + Panel.foot,
                )
        }
    }
}
