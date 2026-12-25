import SwiftUI

/// Lets something come with the list of all calendars, or go with it, at its own time.
struct ListedBy: ViewModifier {
    /// When it comes or goes.
    let time: ListTime
    /// Whether the list is open.
    let isListed: Bool
    /// Whether it is seen in the list, and not in the line.
    let belongsToList: Bool

    func body(content: Content) -> some View {
        content
            .opacity(isListed == belongsToList ? 1 : 0)
            .animation(time.animation(opens: isListed), value: isListed)
    }
}
