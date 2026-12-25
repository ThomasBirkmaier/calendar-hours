import HoursScreen
import SwiftUI

/// What VoiceOver comes to above the strip, one element after the other.
///
/// The order is that of the meaning, and not that of the places. The buttons at the foot speak for
/// themselves.
struct HomeVoice: View {
    /// Where VoiceOver stops.
    let stops: [HomeMeasures.VoiceStop]
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        part(stops.filter { !$0.isBehindEvents })
        part(stops.filter(\.isBehindEvents))
            .accessibilitySortPriority(VoiceOrder.behindEvents)
    }

    private func part(_ part: [HomeMeasures.VoiceStop]) -> some View {
        Board {
            ForEach(part) { stop in
                SpokenView(element: stop.element, take: take)
                    .accessibilityIdentifier(stop.identifier ?? "")
                    .accessibilitySortPriority(Double(stops.count - stop.order))
                    // What can be tapped lies above what is only read.
                    .zIndex(stop.element.tap == nil ? 0 : 1)
                    .fills(stop.box)
            }
        }
        .accessibilityElement(children: .contain)
        .allowsHitTesting(false)
    }
}

extension HomeVoice: @MainActor Equatable {
    static func == (left: Self, right: Self) -> Bool { left.stops == right.stops }
}
