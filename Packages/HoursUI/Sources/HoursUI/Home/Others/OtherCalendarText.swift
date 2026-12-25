import HoursScreen
import SwiftUI

/// The name of a calendar and its hours, with a sign behind them that closes its events.
struct OtherCalendarText: View {
    /// The most room for a name, but not for that of an open calendar.
    static let widest = 130.0
    /// Between the name and the hours.
    static let gap = 6.0
    /// From the end of the hours to the end of the sign.
    static let sign = chevron + half
    /// From the end of the hours to the middle of the sign, and how far this stands above the foot.
    nonisolated private static let chevron = 14.0
    private static let rise = 5.0
    /// Half of the width of the sign.
    private static let half = 4.6

    /// The calendar.
    let figure: OtherCalendarFigure
    /// The most room for its name.
    let room: Double
    /// How much is seen of the sign, from 0 to 1.
    let closing: Double
    @Environment(\.textScale)
    private var text

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Self.gap) {
            AtMostLayout(width: room) {
                Text(verbatim: figure.name)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
            }
            FigureText(text: figure.hours.text ?? "")
                .lettering(
                    HomeDesign.Size.small,
                    .semibold,
                    figure.hours.content == nil ? .soft : .ink,
                )
                .fixedSize()
        }
        .overlay(
            alignment: Alignment(horizontal: .trailing, vertical: .firstTextBaseline)
        ) {
            Chevron(isOpen: true, rise: Self.rise * text)
                .alignmentGuide(.trailing) { $0[HorizontalAlignment.center] - Self.chevron }
                .opacity(closing)
        }
        .padding(.trailing, figure.isOpen ? Self.sign : 0)
        .modifier(OnMiddle())
    }
}
