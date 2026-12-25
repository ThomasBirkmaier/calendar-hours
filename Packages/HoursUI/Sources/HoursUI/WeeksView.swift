import HoursScreen
import SwiftUI

/// The figures, the weeks below them and everything that moves both, or a list when the text is too
/// large for them.
struct WeeksView: View {
    /// The session whose weeks are shown.
    let session: Session
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    /// Whether the window has told how large it is.
    private var hasRoom: Bool {
        session.screen.room.strip(session.screen.pose(at: session.restsFrom)).width > 0
    }

    var body: some View {
        Group {
            if session.screen.room.fits {
                picture
            } else if hasRoom {
                ListView(session: session, take: take)
            }
        }
        .background { StepKeys { session.take($0) } }
        .task(id: session.restsFrom) { await session.waitForRest() }
        .task(id: session.desk.undoEnds) { await session.waitForUndo() }
        .sensoryFeedback(.selection, trigger: session.desk.changes)
    }

    private var picture: some View {
        ZStack(alignment: .topLeading) {
            StripView(session: session)
                .padding(.top, session.stripTop)
                .accessibilitySortPriority(VoiceOrder.strip)
            PictureView(session: session, take: take)
            RestingVoice(session: session, take: take)
        }
        .accessibilityElement(children: .contain)
        .gesture(PinchGesture(report: session.pinch))
    }
}
