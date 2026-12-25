import HoursScreen

extension HomeMeasures {
    /// Returns the foot of the name and the hours of a row.
    ///
    /// Where a cause takes the bar away, they are alone in the row and stand in its middle.
    func foot(of row: PeriodRow, in top: Double) -> Double {
        let foot = top + heights.rowText
        guard row.line == nil else { return foot }
        let lower = HomeDesign.Row.alone.mixed(with: HomeDesign.Row.aloneInNarrow, narrowing)
        return foot + lower * text * (1 - lining)
    }
}
