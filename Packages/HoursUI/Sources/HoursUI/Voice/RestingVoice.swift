import HoursScreen
import SwiftUI

/// Speaks the figures as they are once everything rests.
///
/// Nobody follows a movement by ear. So the elements do not change with each frame, and as long as
/// a hand moves the strip they stay as they were.
struct RestingVoice: View {
    /// The session whose figures are spoken.
    let session: Session
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.textScale)
    private var text
    @Environment(\.displayScale)
    private var density
    @State
    private var last: [HomeMeasures.VoiceStop] = []

    var body: some View {
        let stops = session.hold.isHeld ? last : stops()
        HomeVoice(stops: stops, take: take)
            .equatable()
            .onChange(of: stops, initial: true) { last = $1 }
    }

    /// Returns the stops for the figures at which everything will rest.
    private func stops() -> [HomeMeasures.VoiceStop] {
        let rest = session.moment(ofFrame: session.restsFrom)
        guard let figures = session.figures(at: rest) else { return [] }
        return HomeMeasures(of: session.screen, at: rest, text: text, density: density)
            .stops(of: figures, session.week(at: rest, figures.week.note).rows)
    }
}
