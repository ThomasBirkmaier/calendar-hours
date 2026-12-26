import HoursCore
import HoursScreen

extension Place {
    /// The length of time that the list of all calendars covers, or nil while it is not open.
    ///
    /// The titles of one of its calendars take its place, and the way back leads to it again.
    var unitOfList: Period.Unit? { if case .others(let unit) = open { unit } else { nil } }
}
