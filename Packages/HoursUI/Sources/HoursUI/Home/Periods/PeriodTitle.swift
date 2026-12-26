import HoursScreen
import SwiftUI

/// The name of a month or a year, with the sign that closes its hours.
struct PeriodTitle: View {
    /// From the end of the name to the middle of the chevron, and how far this stands above the
    /// foot.
    private static let chevron = 14.0
    private static let rise = 6.5

    /// What the row says.
    let row: PeriodRow
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Self.chevron - Chevron.Size.half) {
            Text(verbatim: row.name.title)
                .lettering(place.size(of: \.nameSize), .semibold, .ink)
                .minimumScaleFactor(measures.least(HomeDesign.Row.least))
            Chevron(isOpen: true, rise: Self.rise * measures.text)
                .opacity(row.hours.isOpen ? 1 : 0)
                .animation(.calm(Springs.sign), value: row.hours.isOpen)
                .opacity(measures.strengthOfNotes)
        }
        .stands(placeOfName)
    }

    private var placeOfName: TextPlace {
        let (left, right) = (place.columns.left, place.columns.hours)
        // Beside the open days on site, the name has the row for itself.
        let part = HomeDesign.Row.name.mixed(with: 1, measures.share.part(of: 0...1))
        return TextPlace(
            foot: measures.foot(of: row, in: place),
            left: left,
            right: left + (right - left) * part + Self.chevron + Chevron.Size.half,
            lean: .part(0),
        )
    }
}
