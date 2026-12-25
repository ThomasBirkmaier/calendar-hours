import HoursCore
import HoursScreen

/// What stood above the strip before something else opened or closed.
///
/// The page no longer has it then, but the view needs it as long as it fades.
struct HomeMemory: Equatable {
    private var list: Period.Unit?
    private var rate: Step?

    /// Notes what is open now.
    mutating func keep(_ place: Place) {
        list = list(at: place)
        rate = rate(at: place)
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

    /// Returns the step of the days on site that are open, or of the last ones that were.
    func rate(at place: Place) -> Step? {
        place.open?.rate ?? rate
    }
}
