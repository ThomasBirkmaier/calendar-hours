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

    private var isGlass: Bool {
        RunnerView.isGlass(reducesTransparency: reducesTransparency, contrast: contrast)
    }

    private var palette: TonePalette {
        let plain = TonePalette(scheme, contrast)
        return isGlass ? plain.belowGlass() : plain
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: !session.isMoving)) { frame in
            let moment = session.moment(ofFrame: frame.date)
            let scale = session.screen.scale(at: moment)
            let marks = session.picture.marks(on: scale)
            let runner = session.picture.runner(on: scale, isBent: isGlass)
            MeasuredCanvas(meter: session.meter) { context in
                MarkPainter(palette: palette).paint(marks, in: context)
            }
            .overlay(alignment: .topLeading) {
                RunnerView(
                    runner: runner,
                    names: runner.names(among: marks),
                    palette: palette,
                    isGlass: isGlass,
                    meter: session.meter,
                )
            }
            .overlay(alignment: .topLeading) { NamesView(session: session, moment: moment) }
        }
        .task(id: session.restsFrom) { await session.waitForRest() }
    }
}
