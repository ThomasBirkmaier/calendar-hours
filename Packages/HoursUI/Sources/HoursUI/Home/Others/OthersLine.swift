import HoursScreen
import SwiftUI

/// The word for the work and the other calendars side by side, as many as fit.
struct OthersLine: View {
    /// The name of the period whose hours they show.
    let name: String
    /// What has room there, or nil while nothing is seen of it.
    let lineup: OthersLineup?
    /// What stands in the row of the other calendars.
    let stage: OthersStage
    /// Where everything stands.
    let measures: HomeMeasures
    /// How much is seen of the line, from 0 to 1.
    let strength: Double
    /// Does what a tap asks for.
    let take: (Step) -> Void
    /// What was open last, for the sign that still goes.
    @State
    private var last: OpenInLine?

    private var opened: OpenInLine? { lineup?.opened }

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
        .opacity(strength)
        .allowsHitTesting(!stage.isList)
        .fills(measures.boxOfLine)
        .onChange(of: opened, initial: true) { if let opened { last = opened } }
    }
}
