import HoursScreen
import SwiftUI

/// What VoiceOver comes to above the strip, one element after the other.
///
/// The order is that of the meaning, and not that of the places. The events of an other calendar
/// speak for themselves in the middle of it, as the buttons at the foot do behind it.
struct HomeVoice: View {
    /// Where VoiceOver stops.
    let stops: [HomeMeasures.VoiceStop]
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        // Whatever opens, each stop stays the same element, so that VoiceOver does not lose it.
        Board {
            ForEach(stops) { stop in
                SpokenView(element: stop.element, take: take)
                    .accessibilityIdentifier(stop.identifier ?? "")
                    .accessibilitySortPriority(VoiceOrder.priority(of: stop, in: stops))
                    // What can be tapped lies above what is only read.
                    .zIndex(stop.element.tap == nil ? 0 : 1)
                    .fills(stop.box)
            }
        }
        .allowsHitTesting(false)
    }
}

extension HomeVoice: @MainActor Equatable {
    static func == (left: Self, right: Self) -> Bool { left.stops == right.stops }
}
