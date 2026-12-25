import HoursCore
import HoursScreen
import SwiftUI

/// The other calendars side by side, as many as fit.
struct OthersLine: View {
    /// The name of the period whose hours they show.
    let name: String
    /// The calendars that fit, or nil while nothing is seen of them.
    let lineup: OthersLineup?
    /// What stands in the row of the other calendars.
    let stage: OthersStage
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void
    /// The last calendar whose events were open, for the sign that still goes.
    @State
    private var last: CalendarID?

    private var opened: CalendarID? { lineup?.line.figures.first(where: \.isOpen)?.id }

    var body: some View {
        ZStack {
            // It comes unseen, and then all of this gets its strength.
            if let lineup {
                OthersRow(
                    name: name,
                    lineup: lineup,
                    opened: opened ?? last,
                    closing: measures.events.part(of: 0...1),
                    isSeen: !stage.isList,
                    take: take,
                )
                .transition(.identity)
            }
        }
        .modifier(ListedBy(time: .line, stage: stage, belongsToList: false))
        .opacity(stage.tiesLineToEvents ? measures.strengthOfLineAfterList : 1)
        .opacity(measures.strengthOfOthers)
        .allowsHitTesting(!stage.isList)
        .fills(measures.boxOfLine)
        .onChange(of: opened, initial: true) { if let opened { last = opened } }
    }
}
