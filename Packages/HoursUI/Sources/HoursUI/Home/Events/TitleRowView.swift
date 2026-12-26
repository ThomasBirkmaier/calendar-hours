import HoursScreen
import SwiftUI

/// A title with its hours, which a tap opens into its events.
///
/// The only title of a period is always open, so it is only a text.
struct TitleRowView: View {
    /// The title.
    let title: TitleRow
    /// How the texts share the row.
    let shape: TitleShape
    /// Where the texts of all rows stand.
    let grid: EventGrid
    /// Does what a tap asks for.
    let take: (Step) -> Void
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        ZStack {
            if let step = title.step {
                Button {
                    take(step)
                } label: {
                    Color.clear
                }
                .buttonStyle(PressStyle())
                .answersKeys(.step(step), isSeen: true) { take(step) }
                .padding(.horizontal, HomeMeasures.side)
            }
            texts.allowsHitTesting(false)
        }
        .frame(height: grid.height(ofRow: shape.lines))
        .overlay(alignment: .top) { ListLine().modifier(EventColumn(space: grid.space)) }
        // Its day and its fill take a time of their own to go, but they move with the row.
        .geometryGroup()
        .modifier(
            Spoken(
                words: title.spoken,
                state: title.step.map { _ in .of(isOpen: title.isOpen) },
                act: title.step.map { step in { take(step) } },
            )
        )
    }

    private var texts: some View {
        Board {
            Text(verbatim: title.name)
                .modifier(
                    WrappedLettering(size: HomeDesign.Size.small, tone: .ink, line: grid.line)
                )
                .modifier(ClosingSign(isSeen: title.isOpen && title.step != nil))
                .stands(stand(to: shape.name, lean: 0))
            if let day = title.day {
                Text(verbatim: day)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                    .fixedSize()
                    .fades(in: fade, out: fade)
                    .stands(stand(to: shape.day, lean: 1))
            }
            Text(verbatim: title.hours)
                .lettering(HomeDesign.Size.small, .semibold, .ink)
                .fixedSize()
                .stands(stand(to: grid.space.right, lean: 1))
        }
    }

    private var fade: Animation {
        reducesMotion ? .crossing : .easeOut(duration: EventDesign.goes)
    }

    private func stand(to right: Double, lean: Double) -> TextPlace {
        TextPlace(foot: grid.foot, left: grid.space.left, right: right, lean: .part(lean))
    }
}
