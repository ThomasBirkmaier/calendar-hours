import HoursScreen
import SwiftUI

/// All other calendars with their hours, two in a row.
struct OthersList: View {
    /// How long the calendars of the next page take to come.
    private static let turns = 0.2
    private static let inRow = 2

    /// The calendars.
    let others: OtherCalendars
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void

    /// How many calendars have been on the pages before this one.
    @State
    private var first = 0

    private var isListed: Bool { measures.isListed }
    private var cells: [CalendarCell] {
        CalendarCell.page(
            of: others,
            after: first < others.all.count ? first : 0,
            in: measures.cells.count,
        )
    }

    var body: some View {
        ForEach(cells) { cell in
            let time = ListTime.row(cell.id / Self.inRow)
            Button {
                tap(cell.content)
            } label: {
                CalendarCellView(content: cell.content)
                    .padding(.horizontal, HomeMeasures.besideCell)
            }
            .buttonStyle(PressStyle())
            .modifier(ListedBy(time: time, isListed: isListed, belongsToList: true))
            .offset(y: isListed ? 0 : -Falling.way)
            .animation(time.animation(opens: isListed), value: isListed)
            .opacity(measures.strengthOfOthers)
            .allowsHitTesting(isListed)
            .fills(measures.boxOfCell(cell.id))
            .transition(Falling().animation(time.animation(opens: true)))
        }
        .animation(.easeOut(duration: Self.turns), value: first)
    }

    private func tap(_ content: CalendarCell.Content) {
        switch content {
        case .calendar(let figure): take(figure.step)
        case .more: first += measures.cells.count - 1
        }
    }
}
