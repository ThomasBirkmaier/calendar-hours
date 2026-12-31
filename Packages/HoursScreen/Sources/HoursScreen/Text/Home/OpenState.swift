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
        standingDays: nil,
    )

    /// The state of the week on the glass of a widget, which says what the app says of an opened
    /// one.
    static let glass = Self(
        open: .hours(.week),
        below: nil,
        isOnWay: false,
        shownDay: nil,
        showsNote: true,
        showsReasons: true,
        openHours: [.week],
        showsRates: false,
        standingDays: nil,
    )

    /// What is open, or nil at rest.
    ///
    /// Where the days of the week always stand, the hours of the week are open at rest.
    let open: Place.Open?
    /// What is open below the settings, or nil.
    let below: Place.Open?
    /// Whose titles the open list of the calendars marks, also below the settings, or nil.
    private(set) var marked: TitleSource?
    /// Whether the days of the week always stand, as in a wide window, so a tap means what it does
    /// there.
    private(set) var daysStand = false
    /// The event that is read in these days, or nil.
    private(set) var event: DayEvent?
    /// The title whose events are open among others, or nil.
    private(set) var title: EventTitle?
    /// What leads to the titles of the work without any other calendar and of which anything is
    /// seen, so also while it closes: the hours of a month or a year, or these titles in a week.
    private(set) var closing: Place.Open?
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
    /// A finger that pulls the week down shows its days before the week counts as open. Where these
    /// always stand, the hours of the week are among them whatever is open.
    let openHours: Set<Period.Unit>
    /// Whether the settings have pressed the days of the week together where these always stand.
    private(set) var hidesDays = false
    /// Whether the settings are open above figures that lead to what they are set by, as in a
    /// window.
    private(set) var leadsToSettings = false
    /// Whether the strip shows anything of the days behind an attendance rate.
    let showsRates: Bool
    /// The days of the week where they always stand and as long as a window that gets narrow still
    /// shows them so, or nil in the column.
    let standingDays: StandingDays?

    /// Whether anything of the days of the week is seen below its figure.
    var showsDays: Bool { openHours.contains(.week) }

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
        let goal = Pose(at: place, in: screen.room.arrangement)
        let seen = screen.pose(at: time)
        open = place.open(in: screen.room.arrangement)
        below = place.below(in: screen.room.arrangement)
        marked = place.marked
        daysStand = screen.room.arrangement.isWide
        event = daysStand ? place.event : nil
        title = place.title(at: screen.day(at: time))
        // The one that gives way to the other is open further as long as its line is seen.
        let nearer = seen.monthOpen > seen.yearOpen ? Period.Unit.month : .year
        let closesWeek = seen.weekFramed > screen.rest.weekFramed
        closing = seen.periodOpen > 0 ? .hours(nearer) : closesWeek ? .work(.week) : nil
        isOnWay = max(seen.opening, seen.share, seen.settings) < 1
        // A finger that closes the week moves the rows of the days, so the events go before that.
        let isRowMoving = goal.opening > 0 && seen.opening <= Design.DaySheet.stays
        shownDay = isRowMoving ? nil : place.shownDay
        showsNote = screen.room.settingsWay(seen).besideLine > 0
        showsReasons = showsNote && seen.standing < Design.WeekChange.reasonsGo.upperBound
        openHours = Set(
            Period.Unit.allCases.filter { unit in
                max(goal.openHours(of: unit), seen.openHours(of: unit)) > 0
            }
        )
        let pressed = [goal, seen].map { screen.room.settingsWay($0).days }
        hidesDays = pressed.allSatisfy { $0 == 1 }
        leadsToSettings = place.isInSettings && screen.room.hasTitleBar
        showsRates = max(goal.share, seen.share) > 0
        standingDays =
            max(goal.page, seen.page) > 0
            ? StandingDays(calendar: seen.rowSource.calendar) : nil
    }
}
