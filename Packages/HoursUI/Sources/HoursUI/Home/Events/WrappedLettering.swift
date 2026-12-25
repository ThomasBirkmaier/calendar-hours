import HoursScreen
import SwiftUI

/// Writes a small text in as many lines as it needs.
struct WrappedLettering: ViewModifier {
    /// The tone of the text.
    let tone: Tone
    /// From the foot of one line to that of the next one, in points.
    let line: Double
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    private var size: Double { HomeDesign.Size.small * scale }

    func body(content: Content) -> some View {
        content
            .font(.system(size: size))
            .monospacedDigit()
            .foregroundStyle(palette.color(of: tone))
            .modifier(LineHeight(size: size, line: line / size))
    }
}
