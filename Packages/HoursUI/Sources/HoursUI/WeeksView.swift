import SwiftUI

/// The weeks, everything that moves them, and the names of what is on show.
struct WeeksView: View {
    /// The session whose weeks are shown.
    let session: Session

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear.contentShape(.rect).gesture(PullGesture(report: session.drag))
            StripView(session: session).padding(.top, session.stripTop)
            PictureView(session: session).allowsHitTesting(false)
        }
        .gesture(PinchGesture(report: session.pinch))
        .overlay(alignment: .bottom) { TimeBar(session: session) }
    }
}
