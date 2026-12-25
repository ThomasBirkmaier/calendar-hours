import HoursScreen
import SwiftUI

/// Writes a text on one line in the font and the colour that the picture has for it.
struct AnchorLettering: ViewModifier {
    /// How the text is written.
    let anchor: TextAnchor
    @Environment(\.palette)
    private var palette

    func body(content: Content) -> some View {
        content
            .font(Font(anchor.style))
            .foregroundStyle(palette.color(of: anchor.tone))
            .lineLimit(1)
    }
}
