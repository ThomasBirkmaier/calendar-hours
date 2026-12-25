import HoursScreen
import SwiftUI

/// Writes a text in the font of the system, with digits of equal width.
struct Lettering: ViewModifier {
    /// The size for the default text size of the device, in points.
    let size: Double
    /// The weight.
    let weight: Font.Weight
    /// The tone of the text.
    let tone: Tone
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    func body(content: Content) -> some View {
        content
            .font(.system(size: size * scale, weight: weight))
            .monospacedDigit()
            .foregroundStyle(palette.color(of: tone))
            .lineLimit(1)
    }
}
