public import HoursCore

/// What a pointer reads on the strip without a click.
public enum Pointed: Hashable, Sendable {
    /// The week with a number.
    case week(Int)
    /// A day of the grid.
    case day(Day)
}
