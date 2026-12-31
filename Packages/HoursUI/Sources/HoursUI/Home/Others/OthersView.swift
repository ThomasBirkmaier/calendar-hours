import HoursScreen
import SwiftUI

/// The other calendars: a line with some of them, or the list of the work and all of them.
struct OthersView: View {
    /// The name of the period whose hours they show.
    let name: String
    /// The calendars, or nil once a list that had none has closed.
    let others: OtherCalendars?
    /// What has room in the line, or nil when there is nothing.
    let lineup: OthersLineup?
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
            isLeaving: !isListed && lineup?.hasPeriod != true,
            measures: measures,
            strength: strength,
        )
        OthersSign(isOpen: others?.closing != nil, measures: measures)
            .opacity(others == nil ? 0 : 1)
            .animation(.calm(Springs.sign), value: others == nil)
            .opacity(strength)
            .onChange(of: [isListed, isAtRest], initial: true) {
                hasLine = !isListed || (hasLine && !isAtRest)
                hasList = isListed || (hasList && !isAtRest)
            }
    }
}
