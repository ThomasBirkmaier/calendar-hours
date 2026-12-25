/// The weeks of the strip at one moment, each one on its way from what it was to what it is.
struct WeekColumns {
    /// What a week was before the newest change.
    struct Past: Hashable {
        /// What it came from, because the change before the newest one may still be on its way.
        let first: WeekColumn
        let last: WeekColumn

        /// Returns the week a part of the way between both.
        func mixed(_ part: Double) -> WeekColumn {
            part < 1 ? first.mixed(with: last, part) : last
        }
    }

    /// What is known now.
    let now: [Int: WeekColumn]
    /// The weeks that have changed, as they were before.
    let past: [Int: Past]
    /// How far they have gone, from 0 to 1.
    let part: Double
    /// How far they have gone on the way before.
    let lastPart: Double

    /// Returns what a week was before another picture takes the place of this one, or nil when it
    /// has not been read.
    ///
    /// When this picture still waits to set out, nobody has seen anything of it. So the way before
    /// it goes on, and the other picture waits in its place.
    func past(of number: Int) -> Past? {
        guard let column = now[number] else { return nil }
        guard part < 1, let before = past[number] else { return Past(first: column, last: column) }
        return part > 0 ? Past(first: before.mixed(lastPart), last: column) : before
    }

    /// Returns what is seen of a week, or nil when it has not been read.
    subscript(number: Int) -> WeekColumn? {
        guard let column = now[number], part < 1, let before = past[number] else {
            return now[number]
        }
        return before.mixed(lastPart).mixed(with: column, part)
    }
}
