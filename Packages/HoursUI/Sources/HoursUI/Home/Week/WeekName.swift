import HoursScreen
import SwiftUI

/// The name and the dates of the week.
struct WeekName: View {
    /// The name with the dates.
    let name: PeriodName
    /// Whether the days on site of the week are open or still close.
    ///
    /// Their frame takes the place of the dates.
    let isBesideFrame: Bool
    /// Whether the frame has come from another figure, or goes there.
    let travels: Bool
    /// Where everything stands.
    let measures: HomeMeasures

    private var strength: Double {
        let beside = isBesideFrame ? measures.share.rest(of: HomeDesign.Week.datesGo) : 1
        return beside * measures.strengthOfNotes
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: HomeDesign.Week.dates) {
            Text(verbatim: name.title)
                .lettering(HomeDesign.Size.name, .semibold, .ink)
                .layoutPriority(1)
            if let dates = name.dates {
                Text(verbatim: dates)
                    .lettering(HomeDesign.Size.name, .regular, .soft)
                    .opacity(strength)
                    .animation(travels ? .calm(Springs.travel) : nil, value: isBesideFrame)
            }
        }
        .stands(
            TextPlace(
                foot: measures.heights.headline,
                left: measures.columns.left,
                right: measures.columns.right,
                lean: .part(0),
            )
        )
    }
}
