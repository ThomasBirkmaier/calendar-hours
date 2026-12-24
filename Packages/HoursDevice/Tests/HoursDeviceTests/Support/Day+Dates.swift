import HoursCore

extension Month {
    static let january2027 = Self(1, of: 2_027)
    static let february2027 = Self(2, of: 2_027)
    static let april2027 = Self(4, of: 2_027)
}

extension Day {
    /// Two days of an ordinary week, 11 to 17 January 2027.
    static let monday = Self(11, in: .january2027)
    static let wednesday = Self(13, in: .january2027)
}

extension Period {
    /// The week from 11 to 17 January 2027.
    static let week = Self(.week, containing: .monday)
}
