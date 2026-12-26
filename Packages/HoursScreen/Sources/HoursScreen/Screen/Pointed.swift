public import HoursCore

/// What a pointer reads on the strip without a click.
public enum Pointed: Hashable, Sendable {
    /// The week with a number.
    case week(Int)
    /// A day of the grid.
    case day(Day)

    /// The number of the week that it is or lies in.
    var week: Int {
        switch self {
        case .week(let number): number
        case .day(let day): Weeks.number(of: day)
        }
    }
}
