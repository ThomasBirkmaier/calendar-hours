import Foundation

@testable import HoursScreen

extension Formats {
    /// The formats of most tests, with a point in a number and the day before the month.
    static let british = Self(locale: Locale(identifier: "en_GB"))
    /// The formats of the United States, with the month before the day and twelve hours in a clock.
    static let american = Self(locale: Locale(identifier: "en_US"))
    /// The formats of Germany, with a comma in a number.
    static let german = Self(locale: Locale(identifier: "de_DE"))
    /// The formats of Egypt, with digits of their own.
    static let egyptian = Self(locale: Locale(identifier: "ar_EG"))
}
