import HoursScreen
import SwiftUI

/// Draws the weeks and names the one under the cursor, in each frame while something moves.
struct PictureView: View {
    /// The session whose weeks are drawn.
    let session: Session
    @Environment(\.colorScheme)
    private var scheme

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: !session.isMoving)) { frame in
            let moment = session.moment(ofFrame: frame.date)
            let marks = session.picture.marks(on: session.screen.scale(at: moment))
            Canvas { context, _ in
                let painter = MarkPainter(palette: TonePalette(scheme))
                if let meter = session.meter {
                    meter.measure { painter.paint(marks, in: context) }
                } else {
                    painter.paint(marks, in: context)
                }
            }
            .overlay(alignment: .topLeading) { NamesView(session: session, moment: moment) }
        }
        .task(id: session.screen.restsFrom) { await session.waitForRest() }
    }
}
