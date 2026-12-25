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
    /// The lines around what is open.
    let frames: [Mark]
    /// What is open, or nil.
    let open: Place.Open?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @State
    private var memory = HomeMemory()

    /// The other calendars, which still fade when something has just opened in their place.
    private var others: OtherCalendars? {
        let isHidden = open?.hidesOthers == true || measures.strengthOfOthers < 1
        return figures.others ?? (isHidden ? memory.others : nil)
    }
    private var hasCause: Bool { if case .cause = figures.week.note { true } else { false } }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Board {
                // A finger can pull everywhere above the strip, also between the boxes.
                Color.clear
                    .contentShape(.rect)
                    .fills(measures.whole)
                ForEach(measures.boxes(of: figures, week.rows)) { figure in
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
                week: week,
                frames: frames,
                isAtRest: open == nil,
                openRate: memory.rate(with: open),
                measures: measures,
            )
            .allowsHitTesting(false)
            Board {
                CauseRow(note: figures.week.note, place: week.note, take: take)
                    .fills(measures.whole)
                if let others {
                    OthersLine(others: others, measures: measures) { take(.step($0)) }
                }
            }
        }
        .environment(\.hasCause, hasCause)
        .accessibilityHidden(true)
        .onChange(of: open, initial: true) { memory.keep($1) }
        .onChange(of: figures, initial: true) { memory.keep($1) }
    }
}
