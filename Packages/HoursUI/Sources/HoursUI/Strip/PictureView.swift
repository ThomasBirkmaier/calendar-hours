import HoursScreen
import SwiftUI

/// Draws the weeks and names the one under the cursor, in each frame while something moves.
struct PictureView: View {
    /// The session whose weeks are drawn.
    let session: Session
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.accessibilityReduceTransparency)
    private var reducesTransparency

    /// Whether the rims of the glass bend the weeks, which makes them harder to read.
    private var isBent: Bool { !reducesTransparency && contrast == .standard }

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: !session.isMoving)) { frame in
            let moment = session.moment(ofFrame: frame.date)
            let scale = session.screen.scale(at: moment)
            let marks = session.picture.marks(on: scale)
            let runner = session.picture.runner(on: scale, isBent: isBent)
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
        let palette = TonePalette(scheme, contrast)
        MarkPainter(palette: palette).paint(marks, in: context)
        RunnerPainter(palette: palette).paint(runner, in: context)
    }
}
