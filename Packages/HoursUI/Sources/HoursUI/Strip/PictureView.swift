import HoursScreen
import SwiftUI

/// Draws the weeks, the figures of the one under the cursor and the buttons, in each frame while
/// something moves.
struct PictureView: View {
    /// The session whose weeks are drawn.
    let session: Session
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.accessibilityReduceTransparency)
    private var reducesTransparency
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion
    @Environment(\.palette)
    private var plain
    @Environment(\.textScale)
    private var text
    @Environment(\.displayScale)
    private var density

    private var isGlass: Bool {
        RunnerView.isGlass(reducesTransparency: reducesTransparency, contrast: contrast)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: !session.isMoving)) { frame in
            let moment = session.moment(ofFrame: frame.date)
            let figures = session.figures(at: moment)
            ZStack(alignment: .bottom) {
                ZStack(alignment: .topLeading) {
                    weeks(at: moment).allowsHitTesting(false)
                    if let figures { home(figures, at: moment) }
                }
                .transaction { $0.disablesAnimations = reducesMotion }
                // For who wants less motion, a new picture takes the place of the old one.
                .id(session.jumps)
                .transition(.opacity)
                if let figures { BottomBar(figures: figures, take: take) }
            }
            .animation(.crossing, value: session.jumps)
            .environment(\.rollsDigits, session.rolls(at: moment))
        }
        .environment(\.isAtRest, session.isAtRest)
    }

    /// Returns the strip with the glass on it.
    private func weeks(at moment: Date) -> some View {
        let palette = isGlass ? plain.belowGlass() : plain
        let scale = session.screen.scale(at: moment)
        let marks = session.picture.marks(on: scale)
        let runner = session.picture.runner(on: scale, isBent: isGlass)
        return MeasuredCanvas(meter: session.meter) { context in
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
    }

    /// Returns the figures above the strip.
    private func home(_ figures: HomeFigures, at moment: Date) -> some View {
        let measures = HomeMeasures(
            of: session.screen,
            at: moment,
            text: text,
            density: density,
        )
        return HomeView(
            figures: figures,
            open: session.screen.place.open,
            measures: measures,
            take: take,
        )
        .modifier(Pulling(report: session.drag))
    }
}
