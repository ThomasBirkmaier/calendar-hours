import HoursCore

/// A place among the years, where the strip stands while a hand pulls it from one year to another.
struct YearPlace: Hashable {
    /// The number of a year, with the part of the way that the strip has gone to the next one.
    let years: Double

    /// The nearest year.
    var nearest: Period { Self.year(Int(years.rounded())) }
    /// The place one year further on.
    var next: Self { Self(years: years + 1) }
    /// The year that the strip leaves or has left, and the one after it.
    var neighbours: [Period] {
        let last = Int(years.rounded(.down))
        return [Self.year(last), Self.year(last + 1)]
    }
    /// Whether the strip stands on this year, or so near to it that nobody sees the difference.
    var isWhole: Bool {
        abs(distance(to: Self(years: years.rounded()))) < Design.Strip.besideYear
    }

    /// All weeks that touch the year, or as many on the way between two years.
    var weeks: Stretch {
        let last = years.rounded(.down)
        let year = Int(last)
        return Self.weeks(of: year).mixed(with: Self.weeks(of: year + 1), years - last)
    }

    /// Returns a year.
    private static func year(_ number: Int) -> Period {
        Period(.year, containing: Month(1, of: number).first)
    }

    /// Returns all weeks that touch a year.
    private static func weeks(of number: Int) -> Stretch { Stretch(Weeks.touching(year(number))) }
}

extension YearPlace {
    /// Creates the place at which the strip shows some weeks, by the middle between them.
    init(_ weeks: Stretch) {
        let middle = weeks.middle
        let day = Weeks.week(Int(middle.rounded(.down))).days.lowerBound
        var last = day.month.year
        if Self.weeks(of: last).middle > middle { last -= 1 }
        let start = Self.weeks(of: last).middle
        let way = Self.weeks(of: last + 1).middle - start
        years = Double(last) + (middle - start) / way
    }

    /// Returns the place that lies a number of weeks further on.
    func advanced(by count: Double) -> Self {
        let weeks = weeks
        return Self(Stretch(first: weeks.first + count, last: weeks.last + count))
    }

    /// Returns how many weeks the strip goes to another place.
    func distance(to other: Self) -> Double { other.weeks.middle - weeks.middle }
}
