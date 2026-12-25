import Foundation
import HoursCore

/// What is open on the screen, or still seen while it closes.
///
/// A page shows nothing that is not asked for, and a figure knows whether what it is made of is
/// open.
struct OpenState: Hashable {
    /// The state of a widget, in which nothing opens.
    static let nothing = Self(
        open: nil,
        showsList: false,
        shownDay: nil,
        showsDays: false,
        showsRates: false,
    )

    /// What is open, or nil at rest.
    let open: Place.Open?
    /// Whether the list of all other calendars is on show, also below one of them that is open.
    let showsList: Bool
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
    init(of screen: Screen, at time: Date, _ facts: Facts) {
        var place = screen.place
        // Another device can give a calendar a role while its events are open here. It is no other
        // calendar any more then, so what lies behind it is on show. In the same way it can take
        // the last commute title away while an attendance rate is open.
        if place.countsDaysOnSite != facts.countsDaysOnSite {
            place.count(daysOnSite: facts.countsDaysOnSite)
        }
        if case .other(let calendar, _) = place.open, facts.hasRole(calendar) {
            place.closeCalendar()
        }
        let (goal, seen) = (Pose(at: place), screen.pose(at: time))
        open = place.open
        showsList = place.showsList
        shownDay = place.shownDay
        showsDays = max(goal.opening, seen.opening) > 0
        showsRates = max(goal.share, seen.share) > 0
    }
}
