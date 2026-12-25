/// The rows of the days of a week.
struct DayRows {
    /// The upper edge of the first one.
    let top: Double
    /// The height of a whole one, and that of a block in it.
    let row: Double
    let block: Double

    /// Returns the rows on the way to those of another arrangement.
    func mixed(with other: Self, _ part: Double) -> Self {
        Self(
            top: top.mixed(with: other.top, part),
            row: row.mixed(with: other.row, part),
            block: block.mixed(with: other.block, part),
        )
    }
}
