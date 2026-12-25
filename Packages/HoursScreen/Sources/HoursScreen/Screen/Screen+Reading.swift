public import Foundation
public import HoursCore

extension Screen {
    /// Returns the period whose years have to be read when something changes at a moment.
    ///
    /// It is the one to which the strip goes, so that its hours are there when the strip arrives.
    /// The years around today are read in any case. So when the present week is the goal, it is the
    /// period that is seen now, which can be far away: the strip goes home from there, a changed
    /// setting leads it from there, and a hand can take it further meanwhile.
    public func periodToRead(at moment: Date) -> Period {
        let day =
            place.day == today ? day(in: pose(at: moment).nearestWeek, at: moment) : place.day
        return Period(place.unit, containing: day)
    }
}
