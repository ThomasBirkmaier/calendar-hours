import SwiftUI

/// Puts the sign that closes something behind the last line of its name.
struct ClosingSign: ViewModifier {
    /// Whether what it closes is open.
    let isSeen: Bool
    @Environment(\.textScale)
    private var text

    func body(content: Content) -> some View {
        content.overlayPreferenceValue(Text.LayoutKey.self) { layouts in
            GeometryReader { space in
                if let name = layouts.last, let line = name.layout.last {
                    let corner = space[name.origin]
                    let end = line.typographicBounds.rect.maxX
                    Chevron(isOpen: true, rise: 0)
                        .position(
                            x: corner.x + end + OtherCalendarText.chevron,
                            y: corner.y + line.origin.y - OtherCalendarText.rise * text,
                        )
                }
            }
            .opacity(isSeen ? 1 : 0)
        }
    }
}
