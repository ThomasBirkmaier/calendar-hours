import CoreGraphics
import HoursScreen
import SwiftUI

/// What takes a finger in the row of the other calendars, below their texts: all of it opens the
/// list, and its end closes what is open.
struct OthersButtons: View {
    /// The calendars.
    let others: OtherCalendars
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        // In the open list there is nothing to open, so all of its header closes it.
        if let step = others.step, !others.isListed {
            button(step).fills(measures.boxOfRow(isClosable: others.closing != nil))
        }
        if case .step(let step) = others.closing?.tap {
            button(step).fills(others.isListed ? measures.headOfList : measures.boxOfClosing)
        }
    }

    private func button(_ step: Step) -> some View {
        Button {
            take(step)
        } label: {
            Color.clear
        }
        .buttonStyle(PressStyle())
        .answersKeys(.step(step), isSeen: true) { take(step) }
    }
}
