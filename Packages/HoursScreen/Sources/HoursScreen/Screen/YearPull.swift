import HoursCore

/// Where a hand began to pull the strip from one year to another.
struct YearPull: Hashable {
    /// The day that the person read, to which the strip comes back with its year.
    let day: Day
    /// Where the strip stood.
    let place: YearPlace

    /// Returns the day to read in a year.
    func day(in year: Period, today: Day) -> Day {
        year.days.contains(day) ? day : Weeks.entry(to: year, today: today)
    }

    /// Returns the year on which the strip comes to rest.
    ///
    /// A short way leads back. A longer one leads at least to the next year, but the momentum never
    /// leads past one, so that each push goes on by one year.
    ///
    /// - Parameters:
    ///   - now: Where the strip is when the hand leaves it.
    ///   - way: How many weeks its momentum would lead it on.
    ///   - width: The width of a week, in points.
    /// - Returns: The place of a whole year.
    func landing(from now: YearPlace, after way: Double, width: Double) -> YearPlace {
        let goal = now.advanced(by: way)
        let isFar = abs(place.distance(to: goal)) * width > Design.Touch.year
        let years = goal.years - place.years
        let count = isFar ? max(abs(years).rounded(), 1) : 0
        let next = place.years.rounded() + (years < 0 ? -count : count)
        return YearPlace(
            years: next.clamped(to: now.years.rounded(.down)...now.years.rounded(.up))
        )
    }
}
