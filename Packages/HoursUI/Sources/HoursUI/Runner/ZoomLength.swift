/// A length that depends on how much of the time the strip shows.
struct ZoomLength {
    /// The length over a week.
    let week: Double
    /// The length over a month.
    let month: Double
    /// The length over a year.
    let year: Double

    /// Returns the length at a zoom, between those of the two nearest ones.
    ///
    /// Two fingers pull a week wider than it is at rest, and the length grows with it.
    func value(at zoom: Double) -> Double {
        let toMonth = min(zoom, 1)
        let toYear = min(max(zoom - 1, 0), 1)
        return week + (month - week) * toMonth + (year - month) * toYear
    }
}
