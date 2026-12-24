public import HoursCore

extension Period {
    /// The days that a reading covers while the period is on display.
    ///
    /// These are whole years, from the one before the period to the one that the next period ends
    /// in. A step to a neighbour or to another length then has its numbers at once, and the new
    /// reading only replaces them. The year before also fills the lists of titles in January.
    public var daysToRead: ClosedRange<Day> {
        let first = Self(.year, containing: days.lowerBound).advanced(by: -1)
        let last = Self(.year, containing: advanced(by: 1).days.upperBound)
        return first.days.lowerBound...last.days.upperBound
    }
}
