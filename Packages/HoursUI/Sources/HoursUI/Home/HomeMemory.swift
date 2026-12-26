import HoursCore
import HoursScreen

/// What stood above the strip before something else opened or closed.
///
/// The page no longer has it then, but the view needs it as long as it fades.
struct HomeMemory: Equatable {
    private var list: Period.Unit?
    private var daysOnSite: Period.Unit?
    private var stage = OthersStage.line

    /// Notes what is open now.
    mutating func keep(_ place: Place) {
        list = list(at: place)
        daysOnSite = daysOnSite(at: place)
        stage = stage(at: place)
    }

    /// Forgets the list of all calendars once everything rests without it.
    mutating func rest(at place: Place) {
        list = place.unitOfList
    }

    /// Returns the length of time that the list of all calendars covers, or nil when it is neither
    /// open nor still on its way out.
    func list(at place: Place) -> Period.Unit? {
        place.unitOfList ?? list
    }

    /// Returns the length of the period whose days on site are open, or of the last ones that were.
    func daysOnSite(at place: Place) -> Period.Unit? {
        place.open?.unitOnSite ?? daysOnSite
    }

    /// Returns what stands in the row of the other calendars.
    ///
    /// The events of one of them take the place of the list only when it was open right before.
    func stage(at place: Place) -> OthersStage {
        switch place.open {
        case .others: stage.tiesLineToEvents ? .listAfterEvents : .list
        case .other: stage == .line ? .line : .eventsAfterList
        case .hours, .attendance, .remaining, .work, .settings, nil: .line
        }
    }
}
