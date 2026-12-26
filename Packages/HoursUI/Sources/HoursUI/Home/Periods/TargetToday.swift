import HoursScreen
import SwiftUI

/// The words below the mark of today, as long as the hours are open.
struct TargetToday: View {
    /// The mark with its words.
    let today: UpToToday
    /// The upper edge of the row.
    let top: Double
    /// Where everything stands.
    let measures: HomeMeasures

    var body: some View {
        let columns = measures.columns
        ZStack {
            if let text = today.text {
                Text(verbatim: text)
                    .lettering(HomeDesign.Size.note, .semibold, .soft)
                    .transition(.opacity)
            }
        }
        .animation(.calm(Springs.sign), value: today.text == nil)
        .opacity(
            measures.narrowing.rest(of: HomeDesign.Row.todayGoes) * measures.strengthOfNotes
        )
        .stands(
            TextPlace(
                foot: top + measures.heights.month.note,
                left: columns.left,
                right: columns.hours,
                lean: .around(columns.left + (columns.hours - columns.left) * today.place),
            )
        )
    }
}
