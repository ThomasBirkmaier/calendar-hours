import Foundation
import HoursScreen
import SwiftUI

/// What VoiceOver comes to above the strip, one element after the other.
///
/// The order is that of the meaning, and not that of the places. The titles of an other calendar
/// or of the work speak for themselves in the middle of it, as the buttons at the foot do behind
/// it.
struct HomeVoice: View {
    /// Where VoiceOver stops.
    let stops: [HomeMeasures.VoiceStop]
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @AccessibilityFocusState
    private var focus: VoiceName?

    var body: some View {
        // Whatever opens, each stop stays the same element, so that VoiceOver does not lose it.
        Board {
            ForEach(stops) { stop in
                SpokenView(element: stop.element, take: take)
                    .accessibilityIdentifier(stop.identifier ?? "")
                    .accessibilitySortPriority(VoiceOrder.priority(of: stop, in: stops))
                    .accessibilityFocused($focus, equals: stop.id)
                    .zIndex(stop.layer)
                    .fills(stop.box)
            }
        }
        .allowsHitTesting(["1", "3"].contains(UserDefaults.standard.string(forKey: "probe")))
        .onChange(of: stops.map(\.id)) { focus = focus?.next(in: $1) ?? focus }
    }
}

extension HomeVoice: @MainActor Equatable {
    static func == (left: Self, right: Self) -> Bool { left.stops == right.stops }
}
