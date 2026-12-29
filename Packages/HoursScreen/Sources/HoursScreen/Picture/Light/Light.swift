public import HoursCore

/// How much of the picture is lit while a sentence of the settings is read beside it.
///
/// What the sentence is about stays as it is, and all else steps back. So the settings explain the
/// picture, and the picture the settings.
public struct Light: Hashable, Sendable {
    /// What a sentence can be about.
    public enum Part: CaseIterable, Sendable {
        /// The actual hours.
        case hours
        /// The names of the periods and the days.
        case names
        /// The days on site.
        case site
        /// The days at home.
        case home
        /// The ways to work, and the time with them.
        case commute
        /// The attendance rates and their days, but not those of the month.
        case rates
        /// The attendance rate of the month and its days, which are what the goal is for.
        case rateOfMonth
        /// The on-site goal and the days that it still needs.
        case goal
        /// The target hours.
        case target
        /// The reasons for days off.
        case daysOff
        /// The times, dates and months.
        case scale
    }

    /// The light in which everything is seen as it is.
    public static let full = Self(levels: [:], daysOff: [:])

    /// How much is seen of each part that is not whole, from 0 to 1.
    private let levels: [Part: Double]
    /// How much is seen of the dots for the days off with a reason, from 0 to 1.
    ///
    /// They are only there while the sentence about this reason is read.
    let daysOff: [DayOff.Reason: Double]

    /// Creates a light, in which a part without a level is whole.
    init(levels: [Part: Double], daysOff: [DayOff.Reason: Double]) {
        self.levels = levels.filter { $0.value < 1 }
        self.daysOff = daysOff.filter { $0.value > 0 }
    }

    /// Returns the same light for somebody who wants more contrast, in which nothing steps back
    /// far.
    public func withMoreContrast() -> Self {
        Self(
            levels: levels.mapValues { 1 - (1 - $0) * Design.Light.lessForContrast },
            daysOff: daysOff,
        )
    }

    /// Returns how much is seen of a part, from 0 to 1.
    public subscript(part: Part) -> Double { levels[part] ?? 1 }
}
