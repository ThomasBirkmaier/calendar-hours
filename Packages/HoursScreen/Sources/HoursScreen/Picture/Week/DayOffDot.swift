/// Where the dot of a day off stands: behind the hours in the line of the week, and beside the
/// events in the row of the day.
struct DayOffDot: Hashable {
    /// Its middle in the line.
    let line: Double
    /// Its middle in the row.
    let row: Double
    /// How much of it is seen in the row, because beside a long day it has no room there.
    let inRow: Double

    /// Returns the dot on the way to that of another week.
    func mixed(with other: Self, _ part: Double) -> Self {
        Self(
            line: line.mixed(with: other.line, part),
            row: row.mixed(with: other.row, part),
            inRow: inRow.mixed(with: other.inRow, part),
        )
    }
}
