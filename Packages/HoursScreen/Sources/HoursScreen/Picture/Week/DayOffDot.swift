/// Where the dot of a day off stands: behind the hours in the line of the week, and beside the
/// events in the row of the day.
struct DayOffDot: Hashable {
    /// How many hours it stands behind the end of the line.
    let behind: Double
    /// Its middle in the row.
    let row: Double

    /// Returns the dot on the way to that of another week.
    func mixed(with other: Self, _ part: Double) -> Self {
        Self(
            behind: behind.mixed(with: other.behind, part),
            row: row.mixed(with: other.row, part),
        )
    }
}
