public import Foundation

/// Writes hours and shares as the user reads them, in the number format of a region.
public struct HoursFormat: Sendable {
    private static let secondsInTenth: Int64 = 360
    private static let halfTenth: Int64 = 180
    private static let tenthsInHour = 10.0
    private static let secondsInMinute: Int64 = 60
    private static let halfMinute: Int64 = 30
    private static let minutesInHour: Int64 = 60

    private let locale: Locale

    private var style: FloatingPointFormatStyle<Double> {
        .number.precision(.fractionLength(0...1)).locale(locale)
    }

    /// Creates a format with the number format of a locale.
    public init(locale: Locale) {
        self.locale = locale
    }

    /// Returns hours without the unit, with one decimal place unless their number is whole.
    ///
    /// Half a tenth is rounded up.
    public func hours(_ duration: Duration) -> String {
        (tenths(duration) / Self.tenthsInHour).formatted(style)
    }

    /// Returns the actual hours minus the target hours, calculated from both numbers as shown,
    /// with a plus or minus sign unless nothing is left.
    public func difference(_ actual: Duration, _ target: Duration) -> String {
        ((tenths(actual) - tenths(target)) / Self.tenthsInHour)
            .formatted(style.sign(strategy: .always(includingZero: false)))
            .replacing("-", with: "−")
    }

    /// Returns the hours of a single day with their minutes, such as “2 h 15 min”.
    public func hoursAndMinutes(_ duration: Duration) -> String {
        let minutes = (duration.components.seconds + Self.halfMinute) / Self.secondsInMinute
        let (hours, rest) = minutes.quotientAndRemainder(dividingBy: Self.minutesInHour)
        let numbers = IntegerFormatStyle<Int64>.number.locale(locale)
        return "\(hours.formatted(numbers)) h \(rest.formatted(numbers)) min"
    }

    /// Returns a rate in whole percent, without the unit.
    public func percent(_ rate: AttendanceRate) -> String {
        rate.percent.formatted(.number.locale(locale))
    }

    private func tenths(_ duration: Duration) -> Double {
        let seconds = Double(duration.components.seconds + Self.halfTenth)
        return (seconds / Double(Self.secondsInTenth)).rounded(.down)
    }
}
