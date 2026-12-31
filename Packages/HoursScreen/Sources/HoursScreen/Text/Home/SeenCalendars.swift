import HoursCore

/// The other calendars of the home screen, wherever they stand on it.
struct SeenCalendars {
    /// Those on show, or nil when there are none or something else stands in their place.
    let shown: OtherCalendars?
    /// Those that something else covers and that are still seen while it comes or goes, or nil.
    let covered: OtherCalendars?
    /// All of them for a menu, or none on a screen without a title bar.
    let all: [OtherCalendarFigure]

    /// Creates the calendars that a screen shows in a state, at the day of which its figures tell.
    init(
        on screen: Screen,
        _ state: OpenState,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let calendars = { (unit: Period.Unit, target: Place.Open?) in
            let seen = OpenCalendars(
                open: target,
                marked: state.marked,
                turns: state.daysStand ? screen.listPage : nil,
            )
            return OtherCalendars(in: unit, beside: seen, at: day, facts, formats)
        }
        let present = state.unitOfOthers.flatMap { calendars($0, state.open) }
        shown = present
        covered =
            if present == nil, state.isOnWay {
                state.unitOfCoveredOthers.flatMap { calendars($0, state.covered) }
                    ?? state.closing.flatMap { calendars($0.unit, $0) }
            } else {
                nil
            }
        let listed =
            screen.room.hasTitleBar
            ? present ?? calendars(screen.place.unitOfMenu, state.open) : nil
        all = listed?.all ?? []
    }
}
