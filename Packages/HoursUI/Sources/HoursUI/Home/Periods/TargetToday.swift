import HoursScreen
import SwiftUI

/// The words that tell the target up to today, as long as the hours are open: below its mark, or
/// beside a name that stands above the hours.
struct TargetToday: View {
    /// The mark with its words.
    let today: UpToToday
    /// Whether the time with the commute is told as well, which takes this place where only one of
    /// them has room.
    let hasCommute: Bool
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures

    private var columns: Columns { place.columns }
    /// They stand around the mark, or above the hours at the end of the line of the name.
    private var lean: TextPlace.Lean {
        guard place.heights.stacked < 1.0.half else { return .part(1) }
        return .around(columns.left + (columns.hours - columns.left) * today.place)
    }

    var body: some View {
        ZStack {
            if let text = today.text {
                Text(verbatim: text)
                    .lettering(HomeDesign.Size.note, .semibold, .soft)
                    // Belongs to the words, so that they do not come where they give way.
                    .opacity(hasCommute ? place.commute.note : 1)
                    .animation(.calm(Springs.sign), value: hasCommute)
                    .transition(.opacity)
            }
        }
        .animation(.calm(Springs.sign), value: today.text == nil)
        .opacity(
            measures.narrowing.rest(of: HomeDesign.Row.todayGoes) * measures.strengthOfNotes
                * measures.heights.notes
        )
        .stands(
            TextPlace(
                foot: place.height(of: \.note),
                left: columns.left,
                right: columns.hours,
                lean: lean,
            )
        )
    }
}
