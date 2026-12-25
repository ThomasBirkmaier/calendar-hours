import HoursScreen
import SwiftUI

/// A small button with an icon that takes a figure or a month one step further.
struct StepButton<Sign: View>: View {
    /// What VoiceOver speaks, and what a tap does.
    let text: TapText
    /// What the button changes, which VoiceOver speaks after each tap.
    let value: String
    /// Whether nothing is left to do in this direction.
    let isAtEnd: Bool
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// The icon.
    @ViewBuilder
    let sign: Sign

    var body: some View {
        Button {
            if let tap = text.tap { take(tap) }
        } label: {
            sign.opacity(isAtEnd ? StepDesign.weak : 1)
        }
        .disabled(text.tap == nil)
        .accessibilityLabel(Text(verbatim: text.spoken))
        .accessibilityValue(Text(verbatim: value))
    }
}
