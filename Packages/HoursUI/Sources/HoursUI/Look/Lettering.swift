import HoursScreen
import SwiftUI

/// Writes a text in the font of the system, with digits of equal width.
struct Lettering: ViewModifier {
    /// Which part of a point nobody sees, not even at the end of a long text.
    private static let unseen = 1_000.0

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

    /// Returns a tracking that nobody sees, and that is another one for each size of the text.
    ///
    /// The system remembers how much smaller a text had to become to fit, but not for which size of
    /// its font. Without this, a text would end with “…” once the person has made all text larger
    /// while the app runs.
    ///
    /// - Parameter scale: How much larger than by default the device shows text.
    /// - Returns: The tracking in points.
    static func mark(of scale: Double) -> Double { scale / unseen }

    func body(content: Content) -> some View {
        let text =
            content
            .font(font)
            .monospacedDigit()
            .tracking(Self.mark(of: scale))
            .lineLimit(isList ? nil : 1)
        if let tone { text.foregroundStyle(palette.color(of: tone)) } else { text }
    }
}
