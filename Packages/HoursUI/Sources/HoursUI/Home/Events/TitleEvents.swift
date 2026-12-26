import HoursScreen
import SwiftUI

/// The events below a title, one below the other, which take their room only while it is open.
///
/// The titles below give way in each frame by as much as there is room, and the events are only
/// seen inside of it, so none of them ever covers a title.
struct TitleEvents: View {
    /// An event of the title.
    private struct Row: Identifiable {
        /// Its number below the title, counted from 0.
        let id: Int
        /// Its day.
        let day: CalendarDay
        /// Its place among those of the day, counted from 0.
        let place: Int
    }

    /// The title.
    let title: TitleRow
    /// The number of its first event among all rows of the list.
    let first: Int
    /// Where the texts of all rows stand.
    let grid: EventGrid
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    private var rows: [Row] {
        guard title.isOpen else { return [] }
        return title.days.flatMap { day in (0..<day.count).map { (day, $0) } }
            .enumerated()
            .map { Row(id: $0.offset, day: $0.element.0, place: $0.element.1) }
    }
    /// For who wants less motion, the titles below stand in their new place at once, so nothing may
    /// still be seen there.
    private var goes: Animation? { reducesMotion ? nil : .easeOut(duration: EventDesign.goes) }

    var body: some View {
        let height = grid.height(of: Array(repeating: 1, count: title.count))
        Unfolded(part: title.isOpen ? 1 : 0, height: height) {
            LazyVStack(spacing: 0) {
                ForEach(rows) { row in
                    EventRow(day: row.day, place: row.place, grid: grid)
                        .modifier(EventFall(strength: measures.strengthOfEvent(first + row.id)))
                        .transition(
                            AsymmetricTransition(
                                insertion: Falling(depth: reducesMotion ? 0 : Falling.way)
                                    .animation(comes(row.id)),
                                removal: FadeTransition().animation(goes),
                            )
                        )
                }
            }
        }
        .clipped()
    }

    /// Returns how an event comes when its title opens.
    private func comes(_ event: Int) -> Animation {
        let wait = EventDesign.eventsApart * Double(min(event, EventDesign.lastApart))
        return reducesMotion
            ? .crossing : .easeOut(duration: EventDesign.eventComes).delay(wait)
    }
}
