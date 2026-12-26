extension Pose {
    /// How far the days on site of a single week are open, from 0 to 1.
    ///
    /// Without the hours of a month or a year behind them, they are those of the week.
    var weekOfDays: Double {
        let row = monthOpen.clamped(to: 0...1) + yearOpen.clamped(to: 0...1)
        return max(share.clamped(to: 0...1) - row, 0)
    }
}
