import HoursScreen
import SwiftUI

/// A framed word in the list, which opens a question.
struct ListWordStyle: ButtonStyle {
    private static let corner = 8.0
    private static let side = 9.0

    @Environment(\.palette)
    private var palette

    func makeBody(configuration: Configuration) -> some View {
        let line = RoundedRectangle(cornerRadius: Self.corner, style: .circular)
        configuration.label
            .listText(.subheadline, .semibold, .ink)
            .padding(.horizontal, Self.side)
            .frame(minHeight: ListDesign.box)
            .background { line.fill(palette.press).opacity(configuration.isPressed ? 1 : 0) }
            .overlay { line.strokeBorder(palette.color(of: .edge), lineWidth: LineWidth.hair) }
            .contentShape(.rect)
    }
}
