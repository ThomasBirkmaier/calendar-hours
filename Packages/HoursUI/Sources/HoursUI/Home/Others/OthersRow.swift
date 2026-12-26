import HoursScreen
import SwiftUI

/// The length of time, the word for the work, some calendars with their hours, and how many more
/// there are.
struct OthersRow: View {
    /// Half of the space between two calendars, which belongs to the box of each.
    static let side = 9.0
    /// The box of the words for the calendars that are left out, and what they keep free on their
    /// right.
    static let rest = 44.0
    private static let end = 12.0

    /// The name of the period whose hours these are.
    let name: String
    /// What has room in the line.
    let lineup: OthersLineup
    /// What is open in it, or the last that was.
    let opened: OpenInLine?
    /// How much is seen of the sign that closes them, from 0 to 1.
    let closing: Double
    /// Whether it is there to be used, and does not make way for the list of all calendars.
    let isSeen: Bool
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        HStack(spacing: 0) {
            if lineup.hasPeriod { period }
            if let work = lineup.work { button(of: work) }
            ForEach(lineup.figures) { figure in
                button(of: figure)
            }
            Spacer(minLength: 0)
            rest
        }
        .padding(.leading, lineup.hasPeriod ? 0 : -Self.side)
        .buttonStyle(PressStyle())
        .animation(.calm(Springs.others), value: lineup.opened)
        .modifier(Following(text: changing, seconds: Springs.others))
    }

    /// The texts that change from one period to the next, with something behind each of them.
    var changing: String {
        (lineup.hasPeriod ? name : "") + lineup.figures.compactMap(\.hours.text).joined()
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
        if let others = lineup.line?.rest, case .step(let step) = others.tap {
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

    private func button(of work: WorkEntry) -> some View {
        Button {
            take(work.step)
        } label: {
            Text(verbatim: work.text)
                .lettering(HomeDesign.Size.small, .regular, .ink)
                .fixedSize()
                .modifier(
                    LineSign(isOpen: work.isOpen, strength: opened == .work ? closing : 0)
                )
                .padding(.horizontal, Self.side)
        }
        .answersKeys(.step(work.step), isSeen: isSeen) { take(work.step) }
    }

    private func button(of figure: OtherCalendarFigure) -> some View {
        Button {
            take(figure.step)
        } label: {
            OtherCalendarText(
                figure: figure,
                room: figure.isOpen ? lineup.room ?? .infinity : OtherCalendarText.widest,
                closing: opened == .calendar(figure.id) ? closing : 0,
            )
            .padding(.horizontal, Self.side)
        }
        .answersKeys(.step(figure.step), isSeen: isSeen) { take(figure.step) }
    }
}
