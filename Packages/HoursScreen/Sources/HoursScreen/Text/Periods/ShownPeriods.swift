import Foundation
import HoursCore

/// The week under the cursor with the month and the year that stand beside it.
struct ShownPeriods {
    /// The day that says which month and which year these are.
    private let day: Day

    /// Creates the periods that a screen shows at a moment.
    ///
    /// The month and the year are those of today when the week holds today, and otherwise those of
    /// its Thursday, also when the person has chosen another one of its days. Only a year that the
    /// strip frames stays the same in the weeks that it shares with its neighbours.
    init(_ screen: Screen, at time: Date, today: Day) {
        let year = screen.period(.year, at: time).days
        let anchor = Weeks.anchor(of: screen.period(.week, at: time), today: today)
        day =
            screen.staysInYear(at: time)
            ? min(max(anchor, year.lowerBound), year.upperBound)
            : anchor
    }

    /// Returns the period of a length.
    subscript(unit: Period.Unit) -> Period {
        Period(unit, containing: day)
    }
}
