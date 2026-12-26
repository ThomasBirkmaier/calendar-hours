import HoursScreen
import SwiftUI

/// The time with the commute, such as “42 with commute”, below the hours that are open.
///
/// It is one measurement and no sum, so its digits do not count up while the strip runs.
struct WithCommute: View {
    /// The words, or nil when there is nothing to say.
    let text: String?
    /// Where they stand and how much of them is seen, which holds all that takes their place.
    let place: CommutePlace
    /// The columns.
    let columns: Columns

    var body: some View {
        ZStack {
            if let text {
                Text(verbatim: text)
                    .lettering(HomeDesign.Size.note, .regular, .soft)
                    .monospacedDigit()
                    .transition(.opacity)
            }
        }
        .animation(.calm(Springs.sign), value: text == nil)
        .opacity(place.opacity)
        .stands(
            TextPlace(
                foot: place.foot,
                left: columns.left,
                right: columns.hours,
                lean: .part(0),
            )
        )
    }
}
