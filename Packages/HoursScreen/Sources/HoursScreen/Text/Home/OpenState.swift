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
        shownDay: nil,
        showsNote: true,
        showsReasons: true,
        showsDays: false,
        showsRates: false,
    )

    /// What is open, or nil at rest.
    let open: Place.Open?
    /// The day whose events are on show, or nil.
    let shownDay: Day?
    /// Whether anything of the note below the line of the week is seen, which the settings cover.
    let showsNote: Bool
    /// Whether anything of the reasons for days off in this note is seen.
    ///
    /// They go on the first part of the way into the days, which each say it themselves.
    let showsReasons: Bool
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
        let (goal, seen) = (Pose(at: screen.place), screen.pose(at: time))
        open = Self.open(at: screen.place, facts)
        shownDay = screen.place.shownDay
        showsNote = seen.settings < Design.WeekChange.goesForSettings.upperBound
        showsReasons = showsNote && seen.opening < Design.WeekChange.reasonsGo.upperBound
        showsDays = max(goal.opening, seen.opening) > 0
        showsRates = max(goal.share, seen.share) > 0
    }

    /// Returns what is open at a place.
    ///
    /// Another device can give a calendar a role while its events are open here. It is no other
    /// calendar any more then, so what lies behind it is on show. In the same way it can take the
    /// last commute title away while an attendance rate is open.
    private static func open(at place: Place, _ facts: Facts) -> Place.Open? {
        if case .other(let calendar, _) = place.open, facts.hasRole(calendar) {
            place.open?.behind
        } else {
            place.open.flatMap { facts.countsDaysOnSite ? $0 : $0.withoutRates }
        }
    }
}
