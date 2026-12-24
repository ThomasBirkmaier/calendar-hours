/// The weeks of the strip at one moment, each one on its way from what it was to what it is.
struct WeekColumns {
    /// What is known now.
    let now: [Int: WeekColumn]
    /// The weeks that have changed, as they were before.
    let last: [Int: WeekColumn]
    /// How far they have gone, from 0 to 1.
    let part: Double

    /// Returns what is seen of a week, or nil when it has not been read.
    subscript(number: Int) -> WeekColumn? {
        guard let column = now[number], part < 1, let before = last[number] else {
            return now[number]
        }
        return before.mixed(with: column, part)
    }
}
