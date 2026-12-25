import HoursCore
import HoursScreen
import SwiftUI

/// Everything above the strip: what is seen and what a finger touches.
///
/// `HomeVoice` speaks for it.
struct HomeView: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The calendars without a role, or nil when nothing is seen of them.
    let others: OtherCalendars?
    /// The days of the week and the places of their texts.
    let week: WeekDrawing
    /// The rows of the days that take a finger.
    let days: [DayPlace]
    /// The lines around what is open.
    let frames: [Mark]
    /// What is open, or nil.
    let open: Place.Open?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the drawing, or nil.
    let meter: StripMeter?
    /// Shows the next page of the list of all calendars.
    let turn: () -> Void
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.isAtRest)
    private var isAtRest
    @State
    private var memory = HomeMemory()

    /// What closes the list of all calendars, or nil while it is not open.
    var closing: Step? { open?.unitOfList.map { .tap(.others($0)) } }

    /// The name of the period whose hours the other calendars show, or nil when there are none.
    ///
    /// An open list keeps its name in a year without any, because the name closes it. The name then
    /// goes after the list has closed.
    private var nameOfOthers: String? {
        others?.name.title ?? memory.list(with: open).map { figures.name(of: $0).title }
    }
    private var hasCause: Bool { if case .cause = figures.week.note { true } else { false } }

    var body: some View {
        ZStack(alignment: .topLeading) {
            boxes
            HomePicture(
                figures: figures,
                week: week,
                frames: frames,
                isAtRest: open?.leavesFigures != false,
                openRate: memory.rate(with: open),
                measures: measures,
                meter: meter,
            )
            .allowsHitTesting(false)
            Board {
                CauseRow(note: figures.week.note, place: week.note, take: take)
                    .fills(measures.whole)
                if let nameOfOthers {
                    OthersView(
                        name: nameOfOthers,
                        others: others,
                        closing: closing,
                        measures: measures,
                        turn: turn,
                    ) { take(.step($0)) }
                }
            }
        }
        .environment(\.hasCause, hasCause)
        .accessibilityHidden(true)
        .onChange(of: open, initial: true) { memory.keep($1) }
        .onChange(of: isAtRest) { if isAtRest { memory.rest(with: open) } }
    }

    private var boxes: some View {
        Board {
            // A finger can pull everywhere above the strip, also between the boxes.
            Color.clear
                .contentShape(.rect)
                .fills(measures.whole)
            ForEach(measures.boxes(of: figures, days)) { figure in
                Button {
                    take(.step(figure.id))
                } label: {
                    Color.clear
                }
                .fills(figure.box)
            }
        }
        .buttonStyle(PressStyle())
    }
}
