import HoursScreen

extension HomeMeasures {
    /// Returns the foot of the name or the hours of a row.
    ///
    /// Where a cause takes the bar away, they are alone in the row and stand in its middle, but not
    /// when the name stands above the hours.
    func foot(
        of part: KeyPath<RowHeights, Double>,
        _ row: PeriodRow,
        in place: PeriodPlace,
    ) -> Double {
        let foot = place.height(of: part)
        guard row.line == nil else { return foot }
        let alone =
            place.heights.top + place.heights.closedHeight.half + HomeDesign.Row.alone * text
        return alone.mixed(with: foot, max(lining, place.heights.stacked))
    }
}
