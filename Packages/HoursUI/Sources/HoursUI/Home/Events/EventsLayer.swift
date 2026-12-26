import HoursCore
import HoursScreen
import SwiftUI

/// The titles of a calendar or of the work as long as they are seen, also while they close.
struct EventsLayer: View {
    /// The titles that are open, or nil when none are.
    let events: OpenEvents?
    /// Returns where the titles of a period of a length stand at this moment.
    let grid: (Period.Unit) -> EventGrid
    /// What stands in the row of the other calendars.
    let stage: OthersStage
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths
    /// Does what a tap asks for.
    let take: (Step) -> Void
    /// The last titles that were open, for the way on which they close.
    @State
    private var last: OpenEvents?

    var body: some View {
        Board {
            if measures.events > 0, let seen = events ?? last {
                EventsView(
                    events: seen,
                    grid: grid(seen.source.period.unit),
                    measures: measures,
                    widths: widths,
                    take: take,
                )
            }
        }
        .modifier(ListedBy(time: .line, stage: stage, belongsToList: false))
        .disabled(events == nil)
        .accessibilityElement(children: .contain)
        .accessibilityHidden(events == nil)
        .onChange(of: events, initial: true) { if let events { last = events } }
    }
}
