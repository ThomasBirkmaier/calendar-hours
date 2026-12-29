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
    @Environment(\.displayScale)
    private var density

    private var isGlass: Bool {
        RunnerView.isGlass(reducesTransparency: reducesTransparency, contrast: contrast)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: !session.isMoving)) { frame in
            let moment = session.moment(ofFrame: frame.date)
            let figures = session.figures(at: moment)
            let light = session.light(at: moment, hasMoreContrast: contrast == .increased)
            ZStack(alignment: .bottom) {
                ZStack(alignment: .topLeading) {
                    weeks(at: moment, in: light).allowsHitTesting(false)
                    if let figures { home(figures, at: moment, in: light) }
                }
                .environment(\.light, light)
                .transaction { $0.disablesAnimations = reducesMotion }
                // For who wants less motion, a new picture takes the place of the old one.
                .id(session.jumps)
                .transition(.opacity)
                if let figures {
                    settings(figures, at: moment)
                        // Nothing in the text slides for who wants less motion. It crosses by
                        // itself, so VoiceOver and the scroll view keep their place in it.
                        .transaction { if reducesMotion { $0.animation = nil } }
                    notices(figures.notices, at: moment)
                    HomeControls(figures: figures, take: take)
                }
            }
            .animation(.crossing, value: session.jumps)
            .environment(\.rollsDigits, session.rolls(at: moment))
            .sensoryFeedback(trigger: figures?.week.name) { _, _ in
                session.hold.weekTap
            }
        }
        .environment(\.isAtRest, session.isAtRest)
    }

    /// Returns the strip with the glass on it.
    private func weeks(at moment: Date, in light: Light) -> some View {
        let palette = isGlass ? plain.belowGlass() : plain
        let scale = session.screen.scale(at: moment)
        let picture = session.picture.read(by: session.pointing.strip, at: moment).lit(by: light)
        let marks = picture.marks(on: scale)
        let label = picture.label(on: scale, width: session.widths.width(of:in:))
        let runner = picture.runner(on: scale, isBent: isGlass)
        return MeasuredCanvas(meter: session.meter) { context in
            MarkPainter(palette: palette).paint(marks + label, in: context)
        }
        .overlay(alignment: .topLeading) {
            RunnerView(
                runner: runner,
                palette: palette,
                isGlass: isGlass,
                meter: session.meter,
            )
        }
    }

    /// Returns the figures above the strip.
    private func home(
        _ figures: HomeFigures,
        at moment: Date,
        in light: Light,
    ) -> some View {
        let week = session.week(at: moment, figures.week.note, in: light)
        let measures = measures(at: moment)
        let others = figures.seenOthers
        let lineup = others.flatMap { measures.lineup(of: $0, session.widths) }
        return HomeView(
            figures: figures,
            onSite: session.onSite(of: figures, at: moment),
            others: others,
            lineup: lineup,
            events: session.events(of: figures, at: moment, isNamed: lineup?.room != nil),
            eventGrid: { session.eventGrid(of: $0, at: moment) },
            week: week,
            days: session.days(in: week),
            openDay: session.openDay(of: figures, in: week, measures),
            frames: session.frames(at: moment),
            open: session.screen.open,
            measures: measures,
            widths: session.widths,
            meter: session.meter,
            turn: session.turnList,
            point: { session.point(at: $0) },
            ask: { session.read($0, by: .figure) },
            take: take,
        )
        .modifier(Pulling(report: session.drag))
    }

    /// Returns the text of the settings, which a finger scrolls instead of pulling at the figures.
    private func settings(_ figures: HomeFigures, at moment: Date) -> some View {
        let screen = session.screen
        return SettingsLayer(
            page: figures.settingsPage,
            space: screen.room.settingsSpace(screen.pose(at: moment)),
            room: screen.room,
            formats: session.formats,
            take: take,
        ) { session.read($0, by: .sentence) }
        .environment(\.questionOfFigure, session.pointing.questions[.figure])
    }

    /// Returns what has to be said, between the buttons and below the panel that covers them.
    private func notices(_ notices: [Notice], at moment: Date) -> some View {
        let screen = session.screen
        let box = CGRect(screen.room.notices(screen.pose(at: moment)))
        return FootNotices(notices: notices, box: box, take: take)
    }

    private func measures(at moment: Date) -> HomeMeasures {
        session.measures(at: moment, density: density)
    }
}
