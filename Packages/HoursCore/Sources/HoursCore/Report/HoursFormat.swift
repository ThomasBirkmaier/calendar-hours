public import Foundation

/// Writes hours and shares as the user reads them, in the number format of a region.
public struct HoursFormat: Hashable, Sendable {
    private static let secondsInTenth: Int64 = 360
    private static let halfTenth: Int64 = 180
    private static let tenthsInHour = 10.0
    private static let placesOfTenths = 0...1
    private static let secondsInHundredth: Int64 = 36
    private static let halfHundredth: Int64 = 18
    private static let hundredthsInHour = 100.0
    private static let placesOfHundredths = 0...2
    private static let secondsInHour: Int64 = 3_600
    private static let halfHour: Int64 = 1_800

    private let locale: Locale

    /// Creates a format with the number format of a locale.
    public init(locale: Locale) {
        self.locale = locale
    }

    /// Returns hours without the unit, with one decimal place unless their number is whole.
    ///
    /// Half a tenth is rounded up.
    public func hours(_ duration: Duration) -> String {
        (tenths(duration) / Self.tenthsInHour).formatted(style(Self.placesOfTenths))
    }

    /// Returns the actual hours minus the target hours, calculated from both numbers as shown,
    /// with a plus or minus sign unless nothing is left.
    public func difference(_ actual: Duration, _ target: Duration) -> String {
        ((tenths(actual) - tenths(target)) / Self.tenthsInHour)
            .formatted(style(Self.placesOfTenths).sign(strategy: .always(includingZero: false)))
            .replacing("-", with: "−")
    }

    /// Returns the actual hours minus the target hours, calculated from both numbers as shown.
    ///
    /// It says in words what `difference` says with a sign.
    public func shownDifference(_ actual: Duration, _ target: Duration) -> Duration {
        .seconds((tenths(actual) - tenths(target)) * Double(Self.secondsInTenth))
    }

    /// Returns the hours of a single day or of a title without the unit, with up to two decimal
    /// places and without zeros at the end, such as “6.75” or “8.5”.
    ///
    /// Half a hundredth is rounded up.
    public func hoursOfDay(_ duration: Duration) -> String {
        let seconds = duration.components.seconds + Self.halfHundredth
        return (Double(seconds / Self.secondsInHundredth) / Self.hundredthsInHour)
            .formatted(style(Self.placesOfHundredths))
    }

    /// Returns whole hours without the unit, for the months of a year side by side.
    ///
    /// Half an hour is rounded up.
    public func wholeHours(_ duration: Duration) -> String {
        ((duration.components.seconds + Self.halfHour) / Self.secondsInHour)
            .formatted(.number.locale(locale))
    }

    /// Returns a rate in whole percent, without the unit.
    public func percent(_ rate: AttendanceRate) -> String {
        rate.percent.formatted(.number.locale(locale))
    }

    private func tenths(_ duration: Duration) -> Double {
        let seconds = Double(duration.components.seconds + Self.halfTenth)
        return (seconds / Double(Self.secondsInTenth)).rounded(.down)
    }

    private func style(_ decimalPlaces: ClosedRange<Int>) -> FloatingPointFormatStyle<Double> {
        .number.precision(.fractionLength(decimalPlaces)).locale(locale)
    }
}
