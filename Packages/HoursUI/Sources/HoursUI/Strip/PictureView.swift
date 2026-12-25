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
                if let figures {
                    settings(figures, at: moment)
                        // Nothing in the text slides for who wants less motion. It crosses by
                        // itself, so VoiceOver and the scroll view keep their place in it.
                        .transaction { if reducesMotion { $0.animation = nil } }
                    notices(figures.notices, at: moment)
                    BottomBar(figures: figures, take: take)
                }
            }
            .animation(.crossing, value: session.jumps)
            .environment(\.rollsDigits, session.rolls(at: moment))
            .sensoryFeedback(trigger: figures?.week.name) { _, _ in
                // Each week that passes is felt only while a finger moves the strip.
                session.hold.hasFinger ? .selection : nil
            }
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
                palette: palette,
                isGlass: isGlass,
                meter: session.meter,
            )
        }
    }

    /// Returns the figures above the strip.
    private func home(_ figures: HomeFigures, at moment: Date) -> some View {
        let week = session.week(at: moment, figures.week.note)
        let measures = measures(at: moment)
        let others = session.others(of: figures, at: moment, measures)
        let lineup = others.flatMap { measures.lineup(of: $0, session.widths) }
        return HomeView(
            figures: figures,
            others: others,
            lineup: lineup,
            events: session.events(of: figures, at: moment, isNamed: lineup?.room != nil),
            eventGrid: { session.eventGrid(of: $0, at: moment) },
            week: week,
            days: session.days(in: week),
            openDay: session.openDay(of: figures, in: week, measures),
            frames: session.frames(at: moment),
            place: session.screen.place,
            measures: measures,
            widths: session.widths,
            meter: session.meter,
            turn: session.turnList,
            take: take,
        )
        .modifier(Pulling(report: session.drag))
    }

    /// Returns the text of the settings, which a finger scrolls instead of pulling at the figures.
    private func settings(_ figures: HomeFigures, at moment: Date) -> some View {
        SettingsLayer(
            page: figures.settingsPage,
            measures: measures(at: moment),
            rest: measures(at: session.moment(ofFrame: session.restsFrom)),
            formats: session.formats,
            take: take,
        )
    }

    /// Returns what has to be said, between the buttons and below the panel that covers them.
    private func notices(_ notices: [Notice], at moment: Date) -> some View {
        let screen = session.screen
        return Board {
            NoticesView(notices: notices, take: take)
                .accessibilitySortPriority(VoiceOrder.today)
                .fills(CGRect(screen.room.notices(screen.pose(at: moment))))
        }
    }

    private func measures(at moment: Date) -> HomeMeasures {
        session.measures(at: moment, text: text, density: density)
    }
}
