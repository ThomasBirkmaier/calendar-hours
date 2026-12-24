import HoursCore
import HoursScreen

extension Place.Open {
    /// The figure above the strip that has the frame, or nil when none has one.
    ///
    /// The list of the other calendars and one of them on the strip have none of their own, but the
    /// month or the year that is open below them keeps its frame.
    var framedFigure: Step? {
        switch self {
        case .hours, .attendance: .tap(self)
        case .remaining: .tap(.attendance(.month))
        case .others(let unit), .other(_, let unit): unit == .week ? nil : .tap(.hours(unit))
        case .settings: nil
        }
    }
}
