public import HoursCore

extension Pose {
    /// The length of the period whose days on site are seen, or nil while the hours are.
    ///
    /// On the way from one to another it is the one that has more of the way behind it. Days that
    /// close stay those of their period until nothing of them is seen.
    public var daysOnSite: Period.Unit? {
        guard share > 0 else { return nil }
        let row = max(monthOpen, yearOpen)
        guard row > weekOfDays else { return .week }
        return monthOpen > yearOpen ? .month : .year
    }

    /// How far the days on site of a single week are open, from 0 to 1.
    ///
    /// Without the hours of a month or a year behind them, they are those of the week.
    var weekOfDays: Double {
        let row = monthOpen.clamped(to: 0...1) + yearOpen.clamped(to: 0...1)
        return max(share.clamped(to: 0...1) - row, 0)
    }
}
