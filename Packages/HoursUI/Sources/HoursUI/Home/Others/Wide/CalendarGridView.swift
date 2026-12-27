import HoursScreen
import SwiftUI

/// The other calendars in their places on a sheet, behind that of the period.
struct CalendarGridView: View {
    /// The calendars that have a place, with the number of those that have none.
    let lineup: OthersLineup
    /// The places, of which the first one belongs to the period.
    let places: [Box]
    /// The room for the dot in each of them.
    let dots: CalendarCell.Space
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        ForEach(Array(zip(lineup.figures, places.dropFirst())), id: \.0.id) { figure, place in
            button(.calendar(figure), figure.step, at: place)
        }
        if let rest = lineup.line?.rest, case .step(let step) = rest.tap, let last = places.last {
            button(.more(rest.text), step, at: last)
        }
    }

    private func button(
        _ content: CalendarCell.Content,
        _ step: Step,
        at place: Box,
    ) -> some View {
        Button {
            take(step)
        } label: {
            CalendarCellView(content: content, isOnSheet: true, space: dots)
                .padding(.horizontal, HomeMeasures.besideCell)
        }
        .buttonStyle(PressStyle())
        .answersKeys(.step(step), isSeen: true) { take(step) }
        .fills(CGRect(place).insetBy(dx: -HomeMeasures.besideCell, dy: 0))
    }
}
