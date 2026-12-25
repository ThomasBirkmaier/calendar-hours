import HoursScreen
import SwiftUI

/// The list for large text with the buttons of glass above it.
struct ListView: View {
    /// The session whose figures are listed.
    let session: Session
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.textScale)
    private var scale

    var body: some View {
        // Nothing moves here, so the list shows at once where everything will rest.
        if let figures = session.figures(at: session.moment(ofFrame: session.restsFrom)) {
            HomeList(
                figures: figures,
                unit: session.screen.place.unit,
                strip: session.strip,
                formats: session.formats,
                take: take,
            )
            .overlay(alignment: .bottom) { HomeControls(figures: figures, take: take) }
            .environment(\.signScale, min(scale, ListDesign.largestSign))
        }
    }
}
