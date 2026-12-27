import HoursScreen
import SwiftUI

/// Takes the clicks on the events of the days that always stand, and the pointer over them.
///
/// Events can cover each other, and the shorter one counts. So a click asks the drawing which one
/// it means, and no event has a button of its own.
struct EventClicks: View {
    /// The days with their events, whose places are those of this view.
    let week: WeekDrawing
    /// The rows of those that take a click.
    let days: [DayPlace]
    /// Does what a click on an event asks for.
    let take: (Step) -> Void
    /// Reads the event below the pointer, or nil when there is none.
    let point: (DayEvent?) -> Void

    var body: some View {
        Color.clear
            .contentShape(.rect)
            .onTapGesture { place in
                if let event = event(at: Spot(left: place.x, top: place.y)) { take(.event(event)) }
            }
            .modifier(Hovering(read: event(at:), tell: point))
            .accessibilityAddTraits(.isButton)
    }

    /// Returns the event that a click at a place means, or nil when it means none.
    func event(at spot: Spot) -> DayEvent? {
        guard let event = week.event(at: spot),
            days.contains(where: { $0.id == event.day })
        else { return nil }
        return event
    }
}
