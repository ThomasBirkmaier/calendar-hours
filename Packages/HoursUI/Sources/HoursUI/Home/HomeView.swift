import HoursScreen
import SwiftUI

/// Everything above the strip: what is seen and what a finger touches.
///
/// `HomeVoice` speaks for it.
struct HomeView: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// What is open, or nil.
    let open: Place.Open?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @State
    private var trail = FrameTrail()
    @State
    private var memory = HomeMemory()

    /// The other calendars, which still fade when something has just opened in their place.
    private var others: OtherCalendars? {
        let isHidden = open?.hidesOthers == true || measures.strengthOfOthers < 1
        return figures.others ?? (isHidden ? memory.others : nil)
    }
    /// How far something has opened in the place of the line of the week.
    private var opening: Double { max(measures.opening, measures.settings) }
    private var hasCause: Bool { if case .cause = figures.week.note { true } else { false } }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Board {
                // A finger can pull everywhere above the strip, also between the boxes.
                Color.clear
                    .contentShape(.rect)
                    .fills(
                        CGRect(x: 0, y: 0, width: measures.width, height: measures.heights.strip)
                    )
                ForEach(measures.boxes(of: figures)) { figure in
                    Button {
                        take(.step(figure.id))
                    } label: {
                        Color.clear
                    }
                    .fills(figure.box)
                }
            }
            .buttonStyle(PressStyle())
            HomePicture(
                figures: figures,
                note: memory.note(of: figures.week, opening: opening),
                trail: trail.followed(by: open?.framedFigure),
                measures: measures,
            )
            .allowsHitTesting(false)
            Board {
                CauseRow(note: figures.week.note, measures: measures, take: take)
                if let others {
                    OthersLine(others: others, measures: measures) { take(.step($0)) }
                }
            }
        }
        .environment(\.hasCause, hasCause)
        .accessibilityHidden(true)
        .onChange(of: open?.framedFigure, initial: true) { trail = trail.followed(by: $1) }
        .onChange(of: figures, initial: true) { memory.keep($1) }
    }
}
