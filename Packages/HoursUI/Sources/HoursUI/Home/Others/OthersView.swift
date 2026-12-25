import HoursScreen
import SwiftUI

/// The calendars without a role: a line with some of them, or the list of all.
struct OthersView: View {
    /// The calendars.
    let others: OtherCalendars
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void

    @Environment(\.isAtRest)
    private var isAtRest
    /// Whether the list has been open since everything was at rest, so that it still goes.
    @State
    private var hasList = false

    private var isListed: Bool { measures.isListed }

    var body: some View {
        OthersLine(others: others, measures: measures, take: take)
            .onChange(of: [isListed, isAtRest], initial: true) {
                hasList = isListed || (hasList && !isAtRest)
            }
        if isListed || hasList {
            OthersList(others: others, measures: measures, take: take)
        }
        OthersHeader(others: others, measures: measures, take: take)
    }
}
