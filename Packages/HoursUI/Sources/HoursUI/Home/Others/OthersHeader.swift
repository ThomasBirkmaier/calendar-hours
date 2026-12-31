import HoursScreen
import SwiftUI

/// The length of time whose hours the other calendars show.
///
/// It begins their line, and above the list of all of them it stays as its header.
struct OthersHeader: View {
    /// The name of the period.
    let name: String
    /// Whether the name fades, because no calendar is left behind it or one needs its room.
    let isLeaving: Bool
    /// Where everything stands.
    let measures: HomeMeasures
    /// How much is seen of the line that it begins, from 0 to 1.
    let strength: Double

    var body: some View {
        Text(verbatim: name)
            .lettering(HomeDesign.Size.small, .regular, .soft)
            .fixedSize()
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
