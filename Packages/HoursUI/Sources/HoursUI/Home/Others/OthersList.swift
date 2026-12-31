import HoursScreen
import SwiftUI

/// The work and all other calendars with their hours, two in a row.
struct OthersList: View {
    private static let inRow = 2

    /// The calendars.
    let others: OtherCalendars
    /// Whether the list is open or still goes.
    let isShown: Bool
    /// What stands in the row of the other calendars.
    let stage: OthersStage
    /// Where everything stands.
    let measures: HomeMeasures
    /// Shows the next page.
    let turn: () -> Void
    /// Does what a tap asks for.
    let take: (Step) -> Void

    private var isListed: Bool { stage.isList }

    var body: some View {
        Board {
            // Only what comes by itself moves to its place, nothing in a list that comes as one.
            if isShown {
                ForEach(
                    CalendarCell.page(measures.page, of: others, in: measures.cells.count),
                    content: view,
                )
            }
        }
        .fills(measures.whole)
        // Each page is a view of its own. Only the tap that turns it lets the last one fade. A list
        // that opens anew begins with the first page and is still the same view.
        .id(measures.turnedPages)
    }

    /// Does what a tap on a cell asks for.
    func press(_ cell: CalendarCell) {
        switch cell.content {
        case .calendar(let figure): take(figure.step)
        case .more: withAnimation(ListTime.line.animation(opens: true), turn)
        }
    }

    private func view(of cell: CalendarCell) -> some View {
        let time = ListTime.row(cell.id.place / Self.inRow)
        return Button {
            press(cell)
        } label: {
            CalendarCellView(content: cell.content, isOnSheet: false, space: measures.calendarDots)
                .padding(.horizontal, HomeMeasures.besideCell)
        }
        .buttonStyle(PressStyle())
        .answersKeys(cell.tap, isSeen: isListed) { press(cell) }
        .modifier(ListedBy(time: time, stage: stage, belongsToList: true))
        .offset(y: stage == .line ? -Falling.way : 0)
        .animation(time.animation(to: stage, belongsToList: true), value: isListed)
        .opacity(measures.strengthOfCell(cell.id.place))
        .allowsHitTesting(isListed)
        .fills(measures.boxOfCell(cell.id.place))
        .transition(
            // The hours of another week are cut when their calendar is not there any more.
            AsymmetricTransition(
                insertion: Falling(depth: Falling.way).animation(time.animation(opens: true)),
                removal: .identity,
            )
        )
    }
}
