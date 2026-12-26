import HoursScreen
import SwiftUI

/// Takes the clicks on the events of the days that always stand.
///
/// Events can cover each other, and the shorter one counts. So a click asks the drawing which one
/// it means, and no event has a button of its own.
struct EventClicks: View {
    /// The days with their events, whose places are those of this view.
    let week: WeekDrawing
    /// Does what a click on an event asks for.
    let take: (Step) -> Void

    var body: some View {
        Color.clear
            .contentShape(.rect)
            .onTapGesture { place in
                guard let event = week.event(at: Spot(left: place.x, top: place.y)) else { return }
                take(.event(event))
            }
            .accessibilityAddTraits(.isButton)
    }
}
