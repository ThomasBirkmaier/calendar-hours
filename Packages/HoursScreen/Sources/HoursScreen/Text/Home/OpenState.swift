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
        below: nil,
        isOnWay: false,
        shownDay: nil,
        showsNote: true,
        showsReasons: true,
        openHours: [],
        showsRates: false,
    )

    /// What is open, or nil at rest.
    let open: Place.Open?
    /// What is open below the settings, or nil.
    let below: Place.Open?
    /// Whether what is open has not all of its room.
    let isOnWay: Bool
    /// The day whose events are on show, or nil, also while its row moves with the week.
    let shownDay: Day?
    /// Whether anything of the note below the line of the week is seen, which the settings cover.
    let showsNote: Bool
    /// Whether anything of the reasons for days off in this note is seen.
    ///
    /// They go on the first part of the way into the days, which each say it themselves.
    let showsReasons: Bool
    /// The lengths of the periods of whose open hours anything is seen.
    ///
    /// A finger that pulls the week down shows its days before the week counts as open.
    let openHours: Set<Period.Unit>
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
        below = place.below
        isOnWay = max(seen.opening, seen.share, seen.settings) < 1
        // A finger that closes the week moves the rows of the days, so the events go before that.
        let isRowMoving = goal.opening > 0 && seen.opening <= Design.DaySheet.stays
        shownDay = isRowMoving ? nil : place.shownDay
        showsNote = seen.settings < Design.WeekChange.goesForSettings.upperBound
        showsReasons = showsNote && seen.opening < Design.WeekChange.reasonsGo.upperBound
        openHours = Set(
            Period.Unit.allCases.filter { unit in
                max(goal.openHours(of: unit), seen.openHours(of: unit)) > 0
            }
        )
        showsRates = max(goal.share, seen.share) > 0
    }
}
