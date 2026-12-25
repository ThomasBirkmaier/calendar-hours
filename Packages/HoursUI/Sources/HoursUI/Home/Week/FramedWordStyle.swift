import HoursScreen
import SwiftUI

/// A word with a line around it, which opens a question.
struct FramedWordStyle: ButtonStyle {
    /// Between the word and its line.
    private static let head = 3.0
    private static let foot = 4.0
    private static let side = 9.0
    private static let corner = 8.0
    /// How much larger than the line the box for a finger is.
    private static let wider = 4.0
    private static let higher = 10.0

    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    func makeBody(configuration: Configuration) -> some View {
        let line = RoundedRectangle(cornerRadius: Self.corner, style: .circular)
        let width = PixelGrid(density: density).width(LineWidth.hair)
        configuration.label
            .lettering(HomeDesign.Size.small, .semibold, .ink)
            .fixedSize()
            .padding(.horizontal, Self.side)
            .padding(.top, Self.head)
            .padding(.bottom, Self.foot)
            .background { line.fill(palette.press).opacity(configuration.isPressed ? 1 : 0) }
            .overlay { line.strokeBorder(palette.color(of: .edge), lineWidth: width) }
            .padding(.horizontal, Self.wider)
            .padding(.vertical, Self.higher)
            .contentShape(.rect)
            .padding(.horizontal, -Self.wider)
            .padding(.vertical, -Self.higher)
    }
}
