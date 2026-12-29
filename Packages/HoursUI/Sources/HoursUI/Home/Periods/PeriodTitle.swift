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
    /// The form of the name that has room.
    let name: String
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.figureBelowPointer)
    private var figureBelowPointer
    @Environment(\.light)
    private var light

    /// Whether a pointer lies on the hours, which a click would open.
    private var isPointed: Bool {
        !row.hours.isOpen && figureBelowPointer == .hours(row.hours.unit)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Self.chevron - Chevron.Size.half) {
            Text(verbatim: name)
                .lettering(place.size(of: \.nameSize), .semibold, .ink)
                .minimumScaleFactor(measures.least(HomeDesign.Row.least))
                .modifier(
                    FormFade(
                        name: row.name,
                        isShort: name != row.name.title,
                        isUsed: measures.hasTitleBar,
                    )
                )
                .opacity(light[.names])
            Chevron(isOpen: true, rise: Self.rise * measures.text)
                .opacity(row.hours.isOpen ? 1 : 0)
                .animation(.calm(Springs.sign), value: row.hours.isOpen)
                .opacity(measures.strengthOfPeriodNotes)
                .overlay {
                    // In a window a click opens something beside the settings as well.
                    Chevron(isOpen: false, rise: 0)
                        .opacity(isPointed ? 1 : 0)
                        .animation(.calm(Springs.sign), value: isPointed)
                }
        }
        .stands(placeOfName)
    }

    private var placeOfName: TextPlace {
        let (left, right) = (place.columns.left, place.columns.hours)
        // Beside the open days on site, the name has the row for itself. A form that has been
        // chosen has room.
        let alone = place.space.choosesForms ? 1 : measures.share.part(of: 0...1)
        let part = HomeDesign.Row.name.mixed(with: 1, alone)
        return TextPlace(
            foot: measures.foot(of: \.name, row, in: place),
            left: left,
            right: left + (right - left) * part + Self.chevron + Chevron.Size.half,
            lean: .part(0),
        )
    }
}
