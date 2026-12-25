import HoursScreen
import SwiftUI

/// The name of a calendar and its hours, with a line below while it is on the strip.
struct OtherCalendarText: View {
    /// The most room for a name.
    private static let widest = 130.0
    private static let gap = 6.0
    /// From the foot of the text to the line below it.
    nonisolated private static let lower = 8.0

    /// The calendar.
    let figure: OtherCalendarFigure
    /// The hours as they are written.
    let hours: String
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Self.gap) {
            AtMostLayout(width: Self.widest) {
                Text(verbatim: figure.name)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
            }
            FigureText(text: hours)
                .lettering(
                    HomeDesign.Size.small,
                    .semibold,
                    figure.hours.content == nil ? .soft : .ink,
                )
                .fixedSize()
        }
        .overlay(alignment: Alignment(horizontal: .center, vertical: .firstTextBaseline)) {
            if figure.isOpen {
                Rectangle()
                    .fill(palette.color(of: .ink))
                    .frame(height: PixelGrid(density: density).width(LineWidth.target))
                    .alignmentGuide(.firstTextBaseline) { _ in -Self.lower }
            }
        }
        .modifier(OnMiddle())
    }
}
