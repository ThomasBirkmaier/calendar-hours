/// What stands in the row of a day beside its events: why it is off, or that it holds none.
struct DayNote: Hashable {
    let text: MeasuredText
    /// Its left edge.
    let left: Double

    /// Returns the note on the way to that of another week, or nil when that says something else.
    func mixed(with other: Self, _ part: Double) -> Self? {
        guard text == other.text else { return nil }
        return Self(text: text, left: left.mixed(with: other.left, part))
    }
}
