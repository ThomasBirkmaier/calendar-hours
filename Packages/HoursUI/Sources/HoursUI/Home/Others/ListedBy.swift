import SwiftUI

/// Lets something come with the list of all calendars, or go with it, at its own time.
struct ListedBy: ViewModifier {
    /// When it comes or goes.
    let time: ListTime
    /// What is open.
    let stage: OthersStage
    /// Whether it is seen in the list, and not in the line.
    let belongsToList: Bool

    private var isListed: Bool { stage == .list }

    func body(content: Content) -> some View {
        content
            .opacity(isListed == belongsToList ? 1 : 0)
            .animation(time.animation(to: stage, belongsToList: belongsToList), value: isListed)
    }
}
