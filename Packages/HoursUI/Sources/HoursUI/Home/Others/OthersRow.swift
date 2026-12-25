import HoursCore
import HoursScreen
import SwiftUI

/// The length of time, some calendars with their hours, and how many are left out.
struct OthersRow: View {
    /// Half of the space between two calendars, which belongs to the box of each.
    static let side = 9.0
    /// The box of the words for the calendars that are left out, and what they keep free on their
    /// right.
    static let rest = 44.0
    private static let end = 12.0

    /// The name of the period whose hours these are.
    let name: String
    /// The calendars, and whether the period has room in front of them.
    let lineup: OthersLineup
    /// The calendar whose events are open, or the last one that was.
    let opened: CalendarID?
    /// How much is seen of the sign that closes them, from 0 to 1.
    let closing: Double
    /// Whether it is there to be used, and does not make way for the list of all calendars.
    let isSeen: Bool
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        HStack(spacing: 0) {
            if lineup.hasPeriod { period }
            ForEach(lineup.line.figures) { figure in
                Button {
                    take(figure.step)
                } label: {
                    OtherCalendarText(
                        figure: figure,
                        room: figure.isOpen ? lineup.room ?? .infinity : OtherCalendarText.widest,
                        closing: figure.id == opened ? closing : 0,
                    )
                    .padding(.horizontal, Self.side)
                }
                .answersKeys(.step(figure.step), isSeen: isSeen) { take(figure.step) }
            }
            Spacer(minLength: 0)
            rest
        }
        .padding(.leading, lineup.hasPeriod ? 0 : -Self.side)
        .buttonStyle(PressStyle())
        .animation(.calm(Springs.others), value: lineup.line.figures.first(where: \.isOpen)?.id)
        .modifier(
            Following(
                text: lineup.line.figures.compactMap(\.hours.text).joined(),
                seconds: Springs.others,
            )
        )
    }

    /// The room of the name, which another view shows, because it stands at the head of the list as
    /// well.
    private var period: some View {
        Text(verbatim: name)
            .lettering(HomeDesign.Size.small, .regular, .soft)
            .fixedSize()
            .hidden()
            .padding(.trailing, Self.side)
    }

    @ViewBuilder
    private var rest: some View {
        if let others = lineup.line.rest, case .step(let step) = others.tap {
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
            .answersKeys(.step(step), isSeen: isSeen) { take(step) }
        }
    }
}
