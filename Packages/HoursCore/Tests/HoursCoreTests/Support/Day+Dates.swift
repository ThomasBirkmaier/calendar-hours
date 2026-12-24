import HoursCore

extension Day {
    /// The days of an ordinary week, 11 to 17 January 2027.
    static let monday = Self(11, in: .january2027)
    static let tuesday = Self(12, in: .january2027)
    static let wednesday = Self(13, in: .january2027)
    static let thursday = Self(14, in: .january2027)
    static let friday = Self(15, in: .january2027)
    static let saturday = Self(16, in: .january2027)
    static let sunday = Self(17, in: .january2027)

    static let newYearsEve = Self(31, in: .december2026)
    static let newYear = Self(1, in: .january2027)
}
