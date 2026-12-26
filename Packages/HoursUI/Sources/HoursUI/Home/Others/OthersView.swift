import HoursScreen
import SwiftUI

/// The calendars without a role: a line with some of them behind the word for the work, or the list
/// of all.
struct OthersView: View {
    /// The name of the period whose hours they show.
    let name: String
    /// The calendars, or nil once a list that had none has closed.
    let others: OtherCalendars?
    /// What has room in the line, or nil when there is nothing.
    let lineup: OthersLineup?
    /// What closes the list, or nil while it is not open.
    let closing: Step?
    /// What stands in their row.
    let stage: OthersStage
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

    private var isListed: Bool { stage.isList }
    private var strength: Double { measures.strengthOfLine(of: others) }

    var body: some View {
        OthersLine(
            name: name,
            lineup: !isListed || hasLine ? lineup : nil,
            stage: stage,
            measures: measures,
            strength: strength,
            take: take,
        )
        if let others {
            OthersList(
                others: others,
                isShown: isListed || hasList,
                stage: stage,
                measures: measures,
                turn: turn,
                take: take,
            )
        }
        OthersHeader(
            name: name,
            closing: closing,
            isLeaving: closing == nil && lineup?.hasPeriod != true,
            stage: stage,
            measures: measures,
            strength: strength,
            take: take,
        )
        .onChange(of: [isListed, isAtRest], initial: true) {
            hasLine = !isListed || (hasLine && !isAtRest)
            hasList = isListed || (hasList && !isAtRest)
        }
    }
}
