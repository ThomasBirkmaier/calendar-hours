import HoursScreen
import SwiftUI

/// The name of a calendar and its hours, with a sign behind them that closes its titles or, where
/// these do not open, a line below the name.
struct OtherCalendarText: View {
    /// The most room for a name, but not for that of an open calendar.
    static let widest = 130.0
    /// Between the name and the hours.
    static let gap = 6.0
    /// From the end of the hours to the end of the sign.
    static let sign = chevron + Chevron.Size.half
    /// From the end of the hours to the middle of the sign, and how far this stands above the foot.
    nonisolated static let chevron = 14.0
    static let rise = 5.0

    /// The calendar.
    let figure: OtherCalendarFigure
    /// The most room for its name.
    let room: Double
    /// How much is seen of the sign, from 0 to 1.
    let closing: Double
    /// Whether an open calendar has the line and not the sign.
    let isPaged: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Self.gap) {
            AtMostLayout(width: room) {
                Text(verbatim: figure.name)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                    .modifier(WholeName(name: figure.name))
                    .modifier(LineBelow(isSeen: isPaged && figure.isOpen))
            }
            FigureText(text: figure.hours.text ?? "", number: figure.hoursNumber)
                .lettering(
                    HomeDesign.Size.small,
                    .semibold,
                    figure.hours.content == nil ? .soft : .ink,
                )
                .fixedSize()
                // The figure can switch at once, but it moves with its name and its sign.
                .geometryGroup()
        }
        .modifier(LineSign(isOpen: figure.isOpen && !isPaged, strength: isPaged ? 0 : closing))
    }
}
