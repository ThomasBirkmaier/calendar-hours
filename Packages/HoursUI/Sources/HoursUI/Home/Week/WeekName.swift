import HoursScreen
import SwiftUI

/// The name and the dates of the week.
struct WeekName: View {
    /// From the end of the dates to the middle of the chevron that closes the days, and how far
    /// this stands above the foot.
    private static let chevron = 15.0
    private static let rise = 6.0

    /// The name with the dates.
    let name: PeriodName
    /// Whether the days on site of the week are open, or were the last ones that were.
    ///
    /// Their frame takes the place of the dates.
    let isBesideRate: Bool
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.light)
    private var light

    private var strength: Double {
        let beside = isBesideRate ? measures.share.rest(of: HomeDesign.Week.datesGo) : 1
        return beside * measures.strengthOfNotes
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: HomeDesign.Week.dates) {
            Text(verbatim: name.title)
                .lettering(HomeDesign.Size.name, .semibold, .ink)
                .opacity(light[.names])
                .layoutPriority(1)
            if let dates = name.dates {
                HStack(alignment: .firstTextBaseline, spacing: Self.chevron - Chevron.Size.half) {
                    Text(verbatim: dates)
                        .lettering(HomeDesign.Size.name, .regular, .soft)
                        .minimumScaleFactor(measures.least(HomeDesign.Week.leastDates))
                    Chevron(isOpen: true, rise: Self.rise * measures.text)
                        .opacity(measures.opening.part(of: WeekDifference.comes))
                }
                .opacity(strength)
                .animation(.calm(Springs.sign), value: isBesideRate)
            }
        }
        .stands(
            TextPlace(
                foot: measures.footOfName,
                left: measures.columns.left,
                right: measures.endOfName,
                lean: .part(0),
            )
        )
    }
}
