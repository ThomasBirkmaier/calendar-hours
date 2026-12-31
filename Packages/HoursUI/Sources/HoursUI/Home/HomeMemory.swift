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
    mutating func keep(_ open: Place.Open?) {
        list = list(with: open)
        daysOnSite = daysOnSite(with: open)
        stage = stage(with: open)
    }

    /// Forgets the list of all calendars once everything rests without it.
    mutating func rest(with open: Place.Open?) {
        list = open?.unitOfList
    }

    /// Returns the length of time that the list of all calendars covers, or nil when it is neither
    /// open nor still on its way out.
    func list(with open: Place.Open?) -> Period.Unit? {
        open?.unitOfList ?? list
    }

    /// Returns the length of the period whose days on site are open, or of the last ones that were.
    func daysOnSite(with open: Place.Open?) -> Period.Unit? {
        open?.unitOnSite ?? daysOnSite
    }

    /// Returns what stands in the row of the other calendars.
    ///
    /// The titles of one of them take the place of the list only when it was open right before.
    func stage(with open: Place.Open?) -> OthersStage {
        switch open {
        case .others: stage.tiesLineToEvents ? .listAfterEvents : .list
        case .work, .other: stage == .line ? .line : .eventsAfterList
        case .hours, .attendance, .remaining, .settings, nil: .line
        }
    }
}
