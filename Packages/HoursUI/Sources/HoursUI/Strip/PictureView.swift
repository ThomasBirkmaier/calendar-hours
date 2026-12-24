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
            let marks = session.picture.marks(on: scale)
            let runner = session.picture.runner(on: scale)
            Canvas { context, _ in
                if let meter = session.meter {
                    meter.measure { paint(marks, runner, in: context) }
                } else {
                    paint(marks, runner, in: context)
                }
            }
            .overlay(alignment: .topLeading) { NamesView(session: session, moment: moment) }
        }
        .task(id: session.restsFrom) { await session.waitForRest() }
    }

    private func paint(_ marks: [Mark], _ runner: Runner, in context: GraphicsContext) {
        let palette = TonePalette(scheme)
        MarkPainter(palette: palette).paint(marks, in: context)
        RunnerPainter(palette: palette).paint(runner, in: context)
    }
}
