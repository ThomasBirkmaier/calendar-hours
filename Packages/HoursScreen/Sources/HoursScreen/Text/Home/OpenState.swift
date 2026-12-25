import Foundation
import HoursCore

/// What is open on the screen, or still seen while it closes.
///
/// A page shows nothing that is not asked for, and a figure knows whether what it is made of is
/// open.
struct OpenState: Hashable {
    /// The state of a widget, in which nothing opens.
    static let nothing = Self(open: nil, shownDay: nil, showsDays: false, showsRates: false)

    /// What is open, or nil at rest.
    let open: Place.Open?
    /// The day whose events are on show, or nil.
    let shownDay: Day?
    /// Whether anything of the days of the week is seen.
    ///
    /// A finger that pulls the week down shows them before the week counts as open.
    let showsDays: Bool
    /// Whether the strip shows anything of the days behind an attendance rate.
    let showsRates: Bool

    /// Whether the settings are open, with a question or without one.
    var isInSettings: Bool { open?.isSettings == true }
}

extension OpenState {
    /// Creates the state of a screen at a moment.
    ///
    /// What the facts leave nothing of counts as closed, also before the screen has heard of them.
    init(of screen: Screen, at time: Date, _ facts: Facts) {
        var place = screen.place
        place.follow(facts)
        let (goal, seen) = (Pose(at: place), screen.pose(at: time))
        open = place.open
        shownDay = place.shownDay
        showsDays = max(goal.opening, seen.opening) > 0
        showsRates = max(goal.share, seen.share) > 0
    }
}
