import HoursScreen
import SwiftUI

/// All other calendars with their hours, two in a row.
struct OthersList: View {
    private static let inRow = 2

    /// The calendars.
    let others: OtherCalendars
    /// Where everything stands.
    let measures: HomeMeasures
    /// Shows the next page.
    let turn: () -> Void
    /// Does what a tap asks for.
    let take: (Step) -> Void

    private var isListed: Bool { measures.isListed }

    var body: some View {
        ForEach(CalendarCell.page(measures.page, of: others, in: measures.cells.count)) { cell in
            let time = ListTime.row(cell.id.place / Self.inRow)
            Button {
                switch cell.content {
                case .calendar(let figure): take(figure.step)
                case .more: turn()
                }
            } label: {
                CalendarCellView(content: cell.content)
                    .padding(.horizontal, HomeMeasures.besideCell)
            }
            .buttonStyle(PressStyle())
            .modifier(ListedBy(time: time, isListed: isListed, belongsToList: true))
            .offset(y: isListed ? 0 : -Falling.way)
            .animation(time.animation(opens: isListed), value: isListed)
            .opacity(measures.strengthOfCell(cell.id.place))
            .allowsHitTesting(isListed)
            .fills(measures.boxOfCell(cell.id.place))
            .transition(
                // Another page comes as the list does, once the last one has gone like the line.
                AsymmetricTransition(
                    insertion: Falling().animation(time.animation(opens: true)),
                    removal: Falling().animation(ListTime.line.animation(opens: true)),
                )
            )
        }
    }
}
