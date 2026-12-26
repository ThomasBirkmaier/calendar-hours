import HoursScreen
import SwiftUI

/// The titles of a calendar or of the work in a period, the open one with its events below it, or
/// the words for none.
struct TitleRows: View {
    /// The titles.
    let events: OpenEvents
    /// Knows near which of them rows are made.
    let watch: RowWatch
    /// How far down the rows are seen while the list is at its top, because a finger that touches
    /// nothing opens no title.
    let foot: Double
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths
    /// How the rows give way to the events of a title, or nil for at once.
    let animation: Animation?
    /// Does what a tap asks for.
    let take: (Step) -> Void

    private var grid: EventGrid { events.grid }

    var body: some View {
        let titles = watch.titles(of: events, text: measures.text, widths)
        let noEvents = events.page.noEvents
        ZStack(alignment: .top) {
            ForEach(titles.rows) { row in
                VStack(spacing: 0) {
                    TitleRowView(title: row.title, shape: row.shape, grid: grid, take: take)
                        .allowsHitTesting(row.top < foot || watch.hasGoneOn)
                        .modifier(EventFall(strength: measures.strengthOfEvent(row.number)))
                    TitleEvents(
                        title: row.title,
                        first: row.number + 1,
                        grid: grid,
                        measures: measures,
                    )
                }
                .padding(.top, row.top)
            }
            if let noEvents { words(noEvents) }
        }
        .animation(animation, value: events.openTitle)
        // The list has room for the end of the way from its beginning on.
        .frame(height: noEvents == nil ? titles.height : grid.row, alignment: .top)
    }

    private func words(_ text: String) -> some View {
        Board {
            Text(verbatim: text)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .stands(
                    TextPlace(
                        foot: grid.foot,
                        left: grid.space.left,
                        right: grid.space.right,
                        lean: .part(0),
                    )
                )
        }
        .frame(height: grid.row)
        .modifier(EventFall(strength: measures.strengthOfEvent(0)))
    }
}
