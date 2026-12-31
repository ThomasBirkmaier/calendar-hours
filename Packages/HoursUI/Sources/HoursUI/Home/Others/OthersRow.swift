import HoursScreen
import SwiftUI

/// The length of time, some calendars with their hours, and how many more there are.
///
/// Where the days of the week always stand, each calendar is a button. Elsewhere the whole line is
/// a single one, which lies below these texts, see `OthersButtons`.
struct OthersRow: View {
    /// Half of the space between two calendars, which belongs to the box of each.
    static let side = 9.0
    /// The box of the words for the calendars that are left out, and what they keep free on their
    /// right.
    static let rest = 44.0
    nonisolated static let end = 12.0
    /// How long a calendar for which there is room now waits, so that the others have made it, and
    /// how long it takes to come, in seconds.
    static let wait = 0.18
    private static let comes = 0.14
    private static let arrives = Animation.easeOut(duration: comes).delay(wait)

    /// The name of the period whose hours these are.
    let name: String
    /// What has room in the line.
    let lineup: OthersLineup
    /// The one whose titles are open, or the last that was.
    let opened: TitleSource?
    /// How much is seen of the sign behind it, from 0 to 1.
    let choosing: Double
    /// Does what a tap on one of the calendars asks for, or nil where these are only texts.
    let take: ((Step) -> Void)?

    var body: some View {
        HStack(spacing: 0) {
            if lineup.hasPeriod { period }
            ForEach(lineup.figures) { figure in
                // What has no room any more goes at once, so nothing moves over it.
                pressed(figure.step) { text(of: figure) }.fades(in: Self.arrives, out: nil)
            }
            Spacer(minLength: 0)
            rest
        }
        .padding(.leading, lineup.hasPeriod ? 0 : -Self.side)
        .padding(.trailing, lineup.isPaged ? 0 : OthersSign.room)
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
        if let others = lineup.rest, case .step(let step) = others.tap {
            pressed(step) {
                Text(verbatim: others.text)
                    .contentTransition(.identity)
                    .lettering(HomeDesign.Size.small, .semibold, .ink)
                    .fixedSize()
                    .modifier(OnMiddle())
                    .padding(.trailing, Self.end)
                    .frame(width: Self.rest, alignment: .trailing)
            }
            .fades(in: Self.arrives, out: nil)
        }
    }

    /// Returns something that is a button where the calendars are.
    @ViewBuilder
    private func pressed(_ step: Step, @ViewBuilder _ label: () -> some View) -> some View {
        if let take {
            Button {
                take(step)
            } label: {
                label()
            }
            .answersKeys(.step(step), isSeen: true) { take(step) }
        } else {
            // As high as the line, like a button, so that it stands on the same foot.
            label().frame(maxHeight: .infinity)
        }
    }

    private func text(of figure: OtherCalendarFigure) -> some View {
        HStack(spacing: 0) {
            if let dots = lineup.dots {
                TitleDot(source: figure.id, size: dots.dot)
                    .frame(width: dots.name, alignment: .leading)
            }
            OtherCalendarText(
                figure: figure,
                room: lineup.isAlone ? lineup.room ?? .infinity : OtherCalendarText.widest,
                hasSign: lineup.hasChoice,
                choosing: opened == figure.id ? choosing : 0,
                isPaged: lineup.isPaged,
            )
        }
        // Without this the stack stands a pixel lower than the texts beside it.
        .modifier(OnMiddle())
        .padding(.horizontal, Self.side)
    }
}
