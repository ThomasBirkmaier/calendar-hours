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
    /// The columns of the hours.
    let columns: Columns
    /// The foot of the name, on whose line they end where nothing has room below the hours, or nil
    /// where they always have it.
    let footOfName: Double?
    @Environment(\.light)
    private var light

    var body: some View {
        words(seen: place.opacity, on: place.foot, lean: 0)
        if let footOfName, place.besideName > 0 {
            words(seen: place.besideName, on: footOfName, lean: 1)
        }
    }

    /// Returns the words on a line, from its left edge at 0 to its right one at 1.
    private func words(seen: Double, on foot: Double, lean: Double) -> some View {
        ZStack {
            if let text {
                Text(verbatim: text)
                    .lettering(HomeDesign.Size.note, .regular, .soft)
                    .monospacedDigit()
                    .transition(.opacity)
            }
        }
        .animation(.calm(Springs.sign), value: text == nil)
        .opacity(seen * light[.commute])
        .stands(
            TextPlace(foot: foot, left: columns.left, right: columns.hours, lean: .part(lean))
        )
    }
}
