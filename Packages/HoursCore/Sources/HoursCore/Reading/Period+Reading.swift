extension Period {
    /// The days that views need at once while the period is on display.
    ///
    /// These are whole years, from the one before the end of the period to the one that the next
    /// period ends in. A step to a neighbour or to another length then has its figures at once.
    private var surroundingYears: ClosedRange<Day> {
        let first = Self(.year, containing: days.upperBound).advanced(by: -1)
        let last = Self(.year, containing: advanced(by: 1).days.upperBound)
        return first.days.lowerBound...last.days.upperBound
    }

    /// Returns the days that a reading covers while the period is on display.
    ///
    /// These are the years around the period and those around today. So the way back to today has
    /// its figures at once, and the lists of titles hold those of today whatever is on display. The
    /// year before today also fills them in January.
    ///
    /// - Returns: One or two ranges without a common day, the earlier one first. Each one has at
    ///   most three years, as EventKit answers in full for no more than four.
    public func daysToRead(today: Day) -> [ClosedRange<Day>] {
        let current = Self(.year, containing: today).surroundingYears
        let shown = surroundingYears
        guard let first = shown.first(where: { !current.contains($0) }),
            let last = shown.last(where: { !current.contains($0) })
        else { return [current] }
        return [current, first...last].sorted { $0.lowerBound < $1.lowerBound }
    }
}
