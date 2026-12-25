import HoursScreen
import SwiftUI

/// The other calendars side by side, as many as fit.
struct OthersLine: View {
    /// The calendars, or nil while nothing is seen of them.
    let others: OtherCalendars?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void
    @State
    private var widths = TextWidths()

    /// The line with the most calendars that fit.
    private var line: OtherCalendars.Line? {
        others.flatMap { others in
            let space = measures.boxOfLine.size.width
            return OthersRow.longestLine(of: others, in: space, text: measures.text, widths)
        }
    }

    var body: some View {
        ZStack {
            // It comes unseen, and then all of this gets its strength.
            if let others, let line {
                OthersRow(name: others.name.title, line: line, take: take)
                    .id(line.figures.count)
                    .transition(.identity)
            }
        }
        .modifier(ListedBy(time: .line, isListed: measures.isListed, belongsToList: false))
        .opacity(measures.strengthOfOthers)
        .allowsHitTesting(!measures.isListed)
        .fills(measures.boxOfLine)
    }
}
