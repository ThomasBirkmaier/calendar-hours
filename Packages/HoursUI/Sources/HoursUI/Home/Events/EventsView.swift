import HoursScreen
import SwiftUI

/// The titles of a calendar or of the work between the line that names it and the strip.
struct EventsView: View {
    /// The titles.
    let events: OpenEvents
    /// Where their texts stand at this moment, while the space for them opens or closes.
    let grid: EventGrid
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        let plan = EventsPlan(for: events, text: measures.text, widths)
        let list = grid.list(of: plan.counts, below: plan.name)
        line(at: grid.space.top)
        if let name = events.name {
            Text(verbatim: name)
                .modifier(
                    WrappedLettering(size: HomeDesign.Size.small, tone: .soft, line: grid.line)
                )
                .modifier(EventFall(strength: measures.strengthOfEvent(0)))
                // The calendar has just been spoken with its whole name.
                .accessibilityHidden(true)
                .stands(
                    TextPlace(
                        foot: grid.space.top + grid.foot,
                        left: grid.space.left,
                        right: grid.space.right,
                        lean: .part(0),
                    )
                )
            line(at: list.top)
        }
        EventsList(
            events: events,
            plan: plan,
            seen: list.height,
            measures: measures,
            widths: widths,
            take: take,
        )
        .fills(
            measures.box(
                from: 0,
                to: measures.width,
                top: measures.grid.edge(near: list.top),
                foot: grid.space.bottom,
            )
        )
    }

    /// Returns the hairline below which the rows scroll.
    private func line(at top: Double) -> some View {
        ListLine()
            .opacity(measures.strengthOfEvent(0))
            .fills(
                CGRect(
                    x: grid.space.left,
                    y: measures.grid.edge(near: top),
                    width: grid.space.width,
                    height: measures.grid.width(LineWidth.hair),
                )
            )
    }
}
