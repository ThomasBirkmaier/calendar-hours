import HoursCore
import HoursScreen
import SwiftUI

/// Everything above the strip: what is seen and what a finger touches.
///
/// `HomeVoice` speaks for it, also for the events of a day. Only the titles of a calendar and of
/// the work speak for themselves.
struct HomeView: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The days on site beside the hours, also while they go, or nil when there are none.
    let onSite: OnSiteColumn?
    /// The other calendars, or nil when nothing is seen of them.
    let others: OtherCalendars?
    /// Those of them that fit in one line, or nil without any.
    let lineup: OthersLineup?
    /// The titles of the one that is open or of the work, or nil when none are.
    let events: OpenEvents?
    /// Returns where the titles of a period of a length stand now.
    let eventGrid: (Period.Unit) -> EventGrid
    /// The days of the week and the places of their texts.
    let week: WeekDrawing
    /// The rows of the days that take a finger.
    let days: [DayPlace]
    /// The day whose events are open, or nil.
    let openDay: OpenDay?
    /// The line between two leaves, and those around what is open.
    let frames: [Mark]
    /// What is open, or nil at rest.
    let open: Place.Open?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths
    /// Measures the drawing, or nil.
    let meter: StripMeter?
    /// Shows the next page of the list of all calendars.
    let turn: () -> Void
    /// Reads the event below the pointer, or nil when there is none.
    let point: (DayEvent?) -> Void
    /// Reads the question of the settings that a click on the figure below the pointer opens, or
    /// nil when there is none.
    let ask: (Place.Question?) -> Void
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.isAtRest)
    private var isAtRest
    @State
    private var memory = HomeMemory()
    /// The figure below the pointer, or nil beside all of them.
    @State
    private var pointed: SpokenHome.Element.Subject?

    /// The name of the period whose hours the other calendars show, or nil when there are none.
    ///
    /// An open list has a name in a year without any as well, because the name closes it. The name
    /// then goes after the list has closed.
    private var nameOfOthers: String? {
        others?.name.title ?? memory.list(with: open).map { figures.name(of: $0).title }
    }
    private var isInSettings: Bool { if case .settings = open { true } else { false } }
    /// The question that a click on the figure below the pointer opens, or nil.
    private var question: Place.Question? {
        guard isInSettings, let pointed else { return nil }
        return measures.boxes(of: figures, days, openDay).first { $0.id == pointed }?.step.question
    }
    private var hasCause: Bool { if case .cause = figures.week.note { true } else { false } }

    var body: some View {
        ZStack(alignment: .topLeading) {
            unspoken.accessibilityHidden(true)
            EventsLayer(
                events: events,
                grid: eventGrid,
                stage: memory.stage(with: open),
                measures: measures,
                widths: widths,
            ) { take(.step($0)) }
            .accessibilitySortPriority(VoiceOrder.events)
        }
        .environment(\.hasCause, hasCause)
        .environment(\.figureBelowPointer, pointed)
        .modifier(RestingOn(question: question, tell: ask))
        .onChange(of: open, initial: true) { memory.keep($1) }
        .onChange(of: isAtRest) { if isAtRest { memory.rest(with: open) } }
    }

    private var unspoken: some View {
        ZStack(alignment: .topLeading) {
            boxes
            HomePicture(
                figures: figures,
                week: week,
                frames: frames,
                isAtRest: open == nil,
                onSite: onSite,
                daysOnSite: memory.daysOnSite(with: open),
                measures: measures,
                widths: widths,
                meter: meter,
            )
            .allowsHitTesting(false)
            DayLayer(day: openDay, marks: week.marks) { take(.step($0)) }
            Board {
                CauseRow(note: figures.week.note, place: week.note, take: take)
                    .fills(measures.whole)
                seenOthers
            }
        }
    }

    @ViewBuilder
    private var seenOthers: some View {
        if measures.isWide {
            WideOthers(
                others: figures.others,
                lineup: lineup,
                key: figures.dayKey,
                measures: measures,
            ) { take(.step($0)) }
        } else if let nameOfOthers {
            // Those that only fade below something else take no finger.
            if let present = figures.others {
                OthersButtons(others: present, measures: measures) { take(.step($0)) }
            }
            OthersView(
                name: nameOfOthers,
                others: others,
                lineup: lineup,
                stage: memory.stage(with: open),
                measures: measures,
                turn: turn,
            ) { take(.step($0)) }
            .fades(in: nil, out: measures.hasTitleBar ? WideOthers.leaves : nil)
        }
    }

    private var boxes: some View {
        Board {
            if measures.isWide {
                EventClicks(week: week, days: days, take: { take(.step($0)) }, point: point)
                    .fills(measures.whole)
            } else {
                // A finger can pull everywhere above the strip, also between the boxes.
                Color.clear
                    .contentShape(.rect)
                    .fills(measures.whole)
            }
            if openDay != nil {
                // A tap beside the sheet only takes the sheet away.
                Button {
                    take(.step(.back))
                } label: {
                    Color.clear.contentShape(.rect)
                }
                .buttonStyle(.plain)
                // Escape does the same.
                .focusable(false)
                .fills(measures.whole)
            }
            ForEach(measures.boxes(of: figures, days, openDay)) { figure in
                Button {
                    take(.step(figure.step))
                } label: {
                    Color.clear
                }
                // In the settings the words of the sentences do the same.
                .answersKeys(for: figure.id, isSeen: !isInSettings) { take(.step(figure.step)) }
                .onHover { isOver in
                    // The pointer can be over the next figure before it has left this one.
                    if isOver || pointed == figure.id { pointed = isOver ? figure.id : nil }
                }
                .fills(figure.box)
            }
        }
        .buttonStyle(PressStyle())
    }
}
