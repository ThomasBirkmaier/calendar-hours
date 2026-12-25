import HoursScreen
import SwiftUI

/// The name of a calendar and its hours, with a line below while it is on the strip.
struct OtherCalendarText: View {
    /// The most room for a name.
    private static let widest = 130.0
    private static let gap = 6.0

    /// The calendar.
    let figure: OtherCalendarFigure
    /// The hours as they are written.
    let hours: String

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
        .modifier(CalendarLine(isShown: figure.isOpen))
        .modifier(OnMiddle())
    }
}
