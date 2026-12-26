import HoursScreen
import SwiftUI

/// The length of time whose hours the other calendars show.
///
/// It begins their line. Above the list of all of them it is the header that closes it.
struct OthersHeader: View {
    /// The name of the period.
    let name: String
    /// What closes the list, or nil while it is not open.
    let closing: Step?
    /// Whether the name fades, because no calendar is left behind it or one needs its room.
    let isLeaving: Bool
    /// What stands in the row of the other calendars.
    let stage: OthersStage
    /// Where everything stands.
    let measures: HomeMeasures
    /// How much is seen of the line that it begins, from 0 to 1.
    let strength: Double
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        if let closing {
            Button {
                take(closing)
            } label: {
                Color.clear
            }
            .buttonStyle(PressStyle())
            .answersKeys(.step(closing), isSeen: true) { take(closing) }
            .fills(measures.headOfList)
        }
        HStack(
            alignment: .firstTextBaseline,
            spacing: OtherCalendarText.chevron - Chevron.Size.half,
        ) {
            Text(verbatim: name)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .fixedSize()
            Chevron(isOpen: true, rise: OtherCalendarText.rise * measures.text)
                .modifier(ListedBy(time: .sign, stage: stage, belongsToList: true))
        }
        .opacity(isLeaving ? 0 : 1)
        .animation(.calm(Springs.sign), value: isLeaving)
        .opacity(strength)
        .allowsHitTesting(false)
        .stands(
            TextPlace(
                foot: measures.heights.calendars,
                left: measures.columns.left,
                right: measures.columns.right,
                lean: .part(0),
            )
        )
    }
}
