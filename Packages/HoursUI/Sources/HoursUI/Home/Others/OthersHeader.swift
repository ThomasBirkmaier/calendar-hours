import HoursScreen
import SwiftUI

/// The length of time whose hours the other calendars show.
///
/// It begins their line. Above the list of all of them it is the header that closes it.
struct OthersHeader: View {
    /// From the end of the text to the middle of the chevron, and how far this stands above the
    /// foot.
    private static let chevron = 14.0
    private static let rise = 5.0
    /// Half of the width of the chevron.
    private static let half = 4.6

    /// The calendars with the name of the period.
    let others: OtherCalendars
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        if measures.isListed, case .step(let closing) = others.closing?.tap {
            Button {
                take(closing)
            } label: {
                Color.clear
            }
            .buttonStyle(PressStyle())
            .fills(measures.headOfList)
        }
        HStack(alignment: .firstTextBaseline, spacing: Self.chevron - Self.half) {
            Text(verbatim: others.name.title)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .fixedSize()
            Chevron(isOpen: true, rise: Self.rise * measures.text)
                .modifier(ListedBy(time: .sign, isListed: measures.isListed, belongsToList: true))
        }
        .opacity(measures.strengthOfOthers)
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
