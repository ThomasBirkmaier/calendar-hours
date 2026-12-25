import HoursScreen
import SwiftUI

/// The length of time, some calendars with their hours, and how many are left out.
struct OthersRow: View {
    /// Half of the space between two calendars, which belongs to the box of each.
    private static let side = 9.0
    /// The box of the words for the calendars that are left out, and what they keep free on their
    /// right.
    private static let rest = 44.0
    private static let end = 12.0

    /// The name of the period whose hours these are.
    let name: String
    /// The calendars.
    let line: OtherCalendars.Line
    /// Returns the hours of a calendar as they are written.
    let hours: (OtherCalendarFigure) -> String
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        HStack(spacing: 0) {
            // The name stands at the head of the list as well, so another view shows it.
            Text(verbatim: name)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .fixedSize()
                .hidden()
                .padding(.trailing, Self.side)
            ForEach(line.figures) { figure in
                Button {
                    take(figure.step)
                } label: {
                    OtherCalendarText(figure: figure, hours: hours(figure))
                        .padding(.horizontal, Self.side)
                }
            }
            Spacer(minLength: 0)
            if let others = line.rest, case .step(let step) = others.tap {
                Button {
                    take(step)
                } label: {
                    Text(verbatim: others.text)
                        .lettering(HomeDesign.Size.small, .semibold, .ink)
                        .fixedSize()
                        .modifier(OnMiddle())
                        .padding(.trailing, Self.end)
                        .frame(width: Self.rest, alignment: .trailing)
                }
            }
        }
        .buttonStyle(PressStyle())
        .modifier(Following(text: line.figures.map(hours).joined(), seconds: Springs.others))
    }
}
