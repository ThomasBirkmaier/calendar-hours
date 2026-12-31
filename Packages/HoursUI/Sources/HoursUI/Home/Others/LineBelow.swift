import HoursScreen
import SwiftUI

/// Draws a line below the name of the one whose titles are open or that the list marks.
struct LineBelow: ViewModifier {
    /// From the foot of the name to the middle of the line, in points.
    nonisolated private static let way = 5.0

    /// Whether it is there.
    let isSeen: Bool
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    func body(content: Content) -> some View {
        content.overlay(alignment: Alignment(horizontal: .center, vertical: .lastTextBaseline)) {
            let width = PixelGrid(density: density).width(LineWidth.target)
            Rectangle()
                .fill(palette.color(of: .ink))
                .frame(height: width)
                .alignmentGuide(.lastTextBaseline) { $0[VerticalAlignment.center] - Self.way }
                .opacity(isSeen ? 1 : 0)
                .animation(.calm(Springs.sign), value: isSeen)
        }
    }
}
