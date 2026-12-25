import HoursScreen
import SwiftUI

/// Writes a text in as many lines as it needs.
struct WrappedLettering: ViewModifier {
    /// The size for the default text size of the device, in points.
    let size: Double
    /// The tone of the text.
    let tone: Tone
    /// From the foot of one line to that of the next one on the screen, in points.
    let line: Double
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    @Environment(\.isList)
    private var isList

    func body(content: Content) -> some View {
        let text = content.monospacedDigit().foregroundStyle(palette.color(of: tone))
        if isList {
            text.font(.system(ListDesign.style(for: size)))
        } else {
            text.font(.system(size: size * scale))
                .modifier(LineHeight(size: size * scale, line: line / (size * scale)))
        }
    }
}
