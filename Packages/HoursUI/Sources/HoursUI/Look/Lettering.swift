import HoursScreen
import SwiftUI

/// Writes a text in the font of the system, with digits of equal width.
struct Lettering: ViewModifier {
    /// The size for the default text size of the device, in points.
    let size: Double
    /// The weight.
    let weight: Font.Weight
    /// The tone of the text, or nil when something else gives it a colour.
    let tone: Tone?
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale
    @Environment(\.isList)
    private var isList

    private var font: Font {
        isList
            ? .system(ListDesign.style(for: size), weight: weight)
            : .system(size: size * scale, weight: weight)
    }

    func body(content: Content) -> some View {
        let text = content.font(font).monospacedDigit().lineLimit(isList ? nil : 1)
        if let tone { text.foregroundStyle(palette.color(of: tone)) } else { text }
    }
}
