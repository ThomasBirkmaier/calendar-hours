import HoursScreen
import SwiftUI

/// The titles of a calendar or of the work in a period, the open one with its events below it, or
/// the words for none.
struct TitleRows: View {
    /// The titles.
    let events: OpenEvents
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths
    /// Does what a tap asks for.
    let take: (Step) -> Void

    private var grid: EventGrid { events.grid }
    private var titles: [TitleRow] { events.page.titles.content ?? [] }

    var body: some View {
        // While the list comes, only the only title is open, so the numbers are those of the rows.
        ForEach(titles.enumerated(), id: \.element.id) { number, title in
            VStack(spacing: 0) {
                TitleRowView(
                    title: title,
                    shape: events.shape(of: title, text: measures.text, widths),
                    grid: grid,
                    take: take,
                )
                .modifier(EventFall(strength: measures.strengthOfEvent(number)))
                TitleEvents(title: title, first: number + 1, grid: grid, measures: measures)
            }
        }
        if let noEvents = events.page.noEvents {
            Board {
                Text(verbatim: noEvents)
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
}
