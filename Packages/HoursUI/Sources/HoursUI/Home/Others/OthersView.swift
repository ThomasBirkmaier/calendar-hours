import HoursScreen
import SwiftUI

/// The calendars without a role: a line with some of them, or the list of all.
struct OthersView: View {
    /// The name of the period whose hours they show.
    let name: String
    /// The calendars, or nil in a year in which the open list has none.
    let others: OtherCalendars?
    /// What closes the list, or nil while it is not open.
    let closing: Step?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Shows the next page of the list.
    let turn: () -> Void
    /// Does what a tap asks for.
    let take: (Step) -> Void

    @Environment(\.isAtRest)
    private var isAtRest
    /// Whether the line and the list have been there since everything was at rest, so that they
    /// still go.
    @State
    private var hasLine = false
    @State
    private var hasList = false

    private var isListed: Bool { measures.isListed }

    var body: some View {
        OthersLine(
            others: !isListed || hasLine ? others : nil,
            measures: measures,
            take: take,
        )
        if let others, isListed || hasList {
            OthersList(others: others, measures: measures, turn: turn, take: take)
        }
        OthersHeader(
            name: name,
            closing: closing,
            isLeaving: others == nil && closing == nil,
            measures: measures,
            take: take,
        )
        .onChange(of: [isListed, isAtRest], initial: true) {
            hasLine = !isListed || (hasLine && !isAtRest)
            hasList = isListed || (hasList && !isAtRest)
        }
    }
}
