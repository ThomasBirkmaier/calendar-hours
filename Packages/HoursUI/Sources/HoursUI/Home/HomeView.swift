import HoursScreen
import SwiftUI

/// Everything above the strip: what is seen and what a finger touches.
///
/// `HomeVoice` speaks for it.
struct HomeView: View {
    /// What the home screen says.
    let figures: HomeFigures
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
    @State
    private var memory = HomeMemory()

    /// The other calendars, which still fade when something has just opened in their place.
    private var others: OtherCalendars? {
        let isHidden = open?.hidesOthers == true || measures.strengthOfOthers < 1
        return figures.others ?? (isHidden ? memory.others : nil)
    }
    /// The name of the period whose hours the other calendars show, or nil when there are none.
    ///
    /// An open list keeps its name in a year without any, because the name closes it.
    private var nameOfOthers: String? {
        if let others { return others.name.title }
        guard case .others(let unit) = open else { return nil }
        return figures.name(of: unit).title
    }
    /// What closes the list of all calendars, or nil while it is not open.
    private var closing: Step? {
        if let open, case .others = open { .tap(open) } else { nil }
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
                    .transition(OpacityTransition().animation(.calm(Springs.sign)))
                }
            }
        }
        .environment(\.hasCause, hasCause)
        .accessibilityHidden(true)
        .onChange(of: open, initial: true) { memory.keep($1) }
        .onChange(of: figures, initial: true) { memory.keep($1, beside: open) }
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
