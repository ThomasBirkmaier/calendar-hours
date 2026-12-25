import HoursScreen
import SwiftUI

/// A button of glass, which swells and lights up under a finger.
///
/// It is glass of the system with a size of its own, because the button style of the system adds
/// air around its label.
struct GlassButton<Label: View>: View {
    /// What it says and does.
    let text: TapText
    /// The width of the button.
    let width: Double
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// What stands on the button.
    @ViewBuilder
    let label: Label

    var body: some View {
        Button {
            if let tap = text.tap { take(tap) }
        } label: {
            label
                .frame(width: width, height: GlassDesign.button)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .capsule)
        .disabled(text.tap == nil)
        .accessibilityLabel(Text(verbatim: text.spoken))
    }
}
