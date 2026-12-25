import HoursScreen
import SwiftUI

/// The hairline around words that open a question, and the filling while a finger is on them.
struct HairFrame: ViewModifier {
    /// Between a line of text and the hairline above and below it, where nothing else is higher.
    static let head = 3.0
    /// Between the words and the hairline at both ends.
    static let side = 9.0
    static let corner = 8.0

    /// Whether a finger is on the words.
    let isPressed: Bool
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    func body(content: Content) -> some View {
        let line = RoundedRectangle(cornerRadius: Self.corner, style: .circular)
        let width = PixelGrid(density: density).width(LineWidth.hair)
        content
            .padding(.horizontal, Self.side)
            .background { line.fill(palette.press).opacity(isPressed ? 1 : 0) }
            .overlay { line.strokeBorder(palette.color(of: .edge), lineWidth: width) }
    }
}
