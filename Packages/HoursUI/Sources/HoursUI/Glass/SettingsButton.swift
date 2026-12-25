import HoursScreen
import SwiftUI

/// The button that opens the settings, and closes them with a word.
struct SettingsButton: View {
    /// What it says and does.
    let text: TapText
    /// Whether the settings are open.
    let isOpen: Bool
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion
    @Environment(\.palette)
    private var palette

    var body: some View {
        GlassButton(
            text: text,
            width: isOpen ? GlassDesign.done : GlassDesign.button,
            take: take,
        ) {
            ZStack {
                SlidersSign().opacity(isOpen ? 0 : 1)
                Text(verbatim: isOpen ? text.text : "")
                    .font(.system(size: HomeDesign.Size.name, weight: .semibold))
                    .foregroundStyle(palette.color(of: .ink))
                    .fixedSize()
            }
            .animation(.easeInOut(duration: GlassDesign.fade), value: isOpen)
        }
        .animation(reducesMotion ? nil : .calm(GlassDesign.widening), value: isOpen)
    }
}
