import HoursScreen
import SwiftUI

/// What VoiceOver comes to above the strip, one element after the other.
///
/// The order is that of the meaning, and not that of the places. The buttons at the foot speak for
/// themselves.
struct HomeVoice: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        let stops = measures.stops(of: figures)
        Board {
            ForEach(stops) { stop in
                SpokenView(element: stop.element, take: take)
                    .accessibilityIdentifier(stop.name ?? "")
                    .accessibilitySortPriority(Double(stops.count - stop.id))
                    // What can be tapped lies above what is only read.
                    .zIndex(stop.element.tap == nil ? 0 : 1)
                    .fills(stop.box)
            }
        }
        .accessibilityElement(children: .contain)
        .allowsHitTesting(false)
    }
}
