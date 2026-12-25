import HoursCore
import HoursScreen

/// What stood above the strip before something else opened or closed.
///
/// The page no longer has it then, but the view needs it as long as it fades.
struct HomeMemory: Equatable {
    private var list: Period.Unit?
    private var rate: Step?

    /// Notes what is open now.
    mutating func keep(_ open: Place.Open?) {
        list = list(with: open)
        rate = rate(with: open)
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

    /// Returns the step of the days on site that are open, or of the last ones that were.
    func rate(with open: Place.Open?) -> Step? {
        open?.rate ?? rate
    }
}
