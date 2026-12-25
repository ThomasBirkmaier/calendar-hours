import HoursScreen
import SwiftUI

/// Draws a line below a calendar while its hours are on the strip.
struct CalendarLine: ViewModifier {
    /// From the foot of the text to the line below it.
    nonisolated private static let lower = 8.0

    /// Whether the hours of the calendar are on the strip.
    let isShown: Bool
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    func body(content: Content) -> some View {
        content.overlay(
            alignment: Alignment(horizontal: .center, vertical: .firstTextBaseline)
        ) {
            Rectangle()
                .fill(palette.color(of: .ink))
                .frame(height: PixelGrid(density: density).width(LineWidth.target))
                .alignmentGuide(.firstTextBaseline) { _ in -Self.lower }
                .opacity(isShown ? 1 : 0)
                .animation(.calm(Springs.sign), value: isShown)
        }
    }
}
