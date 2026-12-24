import HoursScreen
import SwiftUI

/// Everything above the strip: what is seen, what a finger touches and what VoiceOver speaks.
struct HomeView: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The figure that is open, or nil.
    let open: Step?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @State
    private var trail = FrameTrail()
    /// The other calendars as they were last seen.
    @State
    private var lastOthers: OtherCalendars?

    /// The other calendars, which still fade when something has just opened in their place.
    private var others: OtherCalendars? {
        figures.others ?? (open == nil && figures.opened == nil ? nil : lastOthers)
    }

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
            HomePicture(figures: figures, trail: trail.followed(by: open), measures: measures)
                .allowsHitTesting(false)
            Board {
                CauseRow(note: figures.week.note, measures: measures, take: take)
                if let others {
                    OthersLine(others: others, measures: measures) { take(.step($0)) }
                }
            }
        }
        .accessibilityHidden(true)
        .overlay { HomeVoice(figures: figures, measures: measures, take: take) }
        .onChange(of: open, initial: true) { trail = trail.followed(by: $1) }
        .onChange(of: figures.others, initial: true) { lastOthers = $1 ?? lastOthers }
    }
}
