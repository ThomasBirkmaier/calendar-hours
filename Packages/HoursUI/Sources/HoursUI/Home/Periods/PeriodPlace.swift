import HoursScreen

/// Where a month or a year stands above the strip.
struct PeriodPlace: Equatable {
    /// Its heights and the sizes of its texts.
    let heights: RowHeights
    /// The columns of its hours and of its days on site.
    let columns: Columns
    /// The room of its texts.
    let space: PeriodSpace
    /// How much larger than by default the device shows text.
    let text: Double
    /// Where the time with the commute stands below its hours.
    let commute: CommutePlace

    /// Returns the height of something in it, such as the foot of its name.
    func height(of part: KeyPath<RowHeights, Double>) -> Double {
        heights.top + heights[keyPath: part]
    }

    /// Returns the size of a text in it for a device that shows text as by default.
    ///
    /// The text itself grows with the device.
    func size(of part: KeyPath<RowHeights, Double>) -> Double {
        heights[keyPath: part] / text
    }
}
