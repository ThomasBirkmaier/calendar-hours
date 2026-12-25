import HoursScreen
import SwiftUI

/// Writes a text in a style of the system, which grows up to the largest size and wraps.
struct ListText: ViewModifier {
    /// The style.
    let style: Font.TextStyle
    /// The weight.
    let weight: Font.Weight
    /// The tone of the text.
    let tone: Tone
    @Environment(\.palette)
    private var palette

    func body(content: Content) -> some View {
        content
            .font(.system(style, weight: weight))
            .monospacedDigit()
            .foregroundStyle(palette.color(of: tone))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}
