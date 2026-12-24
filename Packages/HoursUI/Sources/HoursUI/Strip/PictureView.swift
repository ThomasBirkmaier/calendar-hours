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
            let scale = session.screen.scale(at: moment)
            let pose = session.screen.pose(at: moment)
            let marks = session.picture.marks(on: scale)
            let strip = session.screen.room.strip(pose)
            MeasuredCanvas(meter: session.meter) { context in
                MarkPainter(palette: TonePalette(scheme), bend: nil).paint(marks, in: context)
            }
            .overlay(alignment: .topLeading) {
                RunnerView(
                    runner: Runner(at: scale.cursor, on: strip, zoom: pose.zoom),
                    marks: marks,
                    meter: session.meter,
                )
            }
            .overlay(alignment: .topLeading) { NamesView(session: session, moment: moment) }
        }
        .task(id: session.restsFrom) { await session.waitForRest() }
    }
}
