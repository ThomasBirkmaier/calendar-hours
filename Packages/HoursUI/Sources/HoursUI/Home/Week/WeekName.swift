import HoursScreen
import SwiftUI

/// The name and the dates of the week.
struct WeekName: View {
    /// From the end of the dates to the middle of the chevron that closes the days, and how far
    /// this stands above the foot.
    private static let chevron = 15.0
    private static let rise = 6.0
    /// Half of the width of the chevron.
    private static let half = 4.6

    /// The name with the dates.
    let name: PeriodName
    /// Whether the days on site of the week are open, or were the last ones that were.
    ///
    /// Their frame takes the place of the dates.
    let isBesideRate: Bool
    /// Where everything stands.
    let measures: HomeMeasures

    private var strength: Double {
        let beside = isBesideRate ? measures.share.rest(of: HomeDesign.Week.datesGo) : 1
        return beside * measures.strengthOfNotes
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: HomeDesign.Week.dates) {
            Text(verbatim: name.title)
                .lettering(HomeDesign.Size.name, .semibold, .ink)
                .layoutPriority(1)
            if let dates = name.dates {
                HStack(alignment: .firstTextBaseline, spacing: Self.chevron - Self.half) {
                    Text(verbatim: dates)
                        .lettering(HomeDesign.Size.name, .regular, .soft)
                        .minimumScaleFactor(HomeDesign.Week.leastDates)
                    Chevron(isOpen: true, rise: Self.rise * measures.text)
                        .opacity(measures.opening.part(of: WeekDifference.comes))
                }
                .opacity(strength)
                .animation(.calm(Springs.sign), value: isBesideRate)
            }
        }
        .stands(
            TextPlace(
                foot: measures.heights.headline,
                left: measures.columns.left,
                right: measures.endOfName,
                lean: .part(0),
            )
        )
    }
}
