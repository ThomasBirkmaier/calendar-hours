import HoursCore
import HoursScreen

extension Place.Open {
    /// The length of time that the list of all calendars covers, or nil when it is something else.
    ///
    /// The titles of one of its calendars take its place, and the way back leads to it again.
    var unitOfList: Period.Unit? { if case .others(let unit) = self { unit } else { nil } }
}
