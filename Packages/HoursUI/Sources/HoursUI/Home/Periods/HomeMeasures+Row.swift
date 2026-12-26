import HoursScreen

extension HomeMeasures {
    /// Returns the foot of the name and the hours of a row.
    ///
    /// Where a cause takes the bar away, they are alone in the row and stand in its middle.
    func foot(of row: PeriodRow, in place: PeriodPlace) -> Double {
        let foot = place.height(of: \.figure)
        guard row.line == nil else { return foot }
        let alone = place.heights.top + place.heights.height.half + HomeDesign.Row.alone * text
        return alone.mixed(with: foot, lining)
    }
}
