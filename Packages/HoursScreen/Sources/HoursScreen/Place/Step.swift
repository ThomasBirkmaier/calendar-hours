public import HoursCore

/// What a person can ask the screen for, whatever they do it with.
public enum Step: Hashable, Sendable {
    /// Opens something, or closes it when it is open.
    case tap(Place.Open)
    /// Goes to the week with a number.
    case visit(week: Int)
    /// Shows the events of a day, or hides them when they are on show.
    case day(Day)
    /// Goes a number of the weeks, months or years on that the strip frames, or back for a
    /// negative number.
    case move(Int)
    /// Goes to today.
    case today
    /// Goes back one step.
    case back
}
