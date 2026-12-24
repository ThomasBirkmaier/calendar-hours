import HoursCore

extension Day {
    /// Wednesday, 13 January 2027.
    static let wednesday = january(13)

    /// Returns a day of January 2027.
    static func january(_ number: Int) -> Self {
        Self(number, in: Month(1, of: 2_027))
    }
}
