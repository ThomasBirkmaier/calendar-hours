public import Foundation

/// Writes hours and shares as the user reads them, in the number format of a region.
public struct HoursFormat: Sendable {
    private static let secondsInTenth: Int64 = 360
    private static let halfTenth: Int64 = 180
    private static let tenthsInHour = 10.0

    private let locale: Locale

    private var style: FloatingPointFormatStyle<Double> {
        .number.precision(.fractionLength(1)).locale(locale)
    }

    /// Creates a format with the number format of a locale.
    public init(locale: Locale) {
        self.locale = locale
    }

    /// Returns hours with one decimal place and without the unit, half a tenth rounded up.
    public func hours(_ duration: Duration) -> String {
        tenths(duration).formatted(style)
    }

    /// Returns hours like `hours(_:)`, with a plus or minus sign unless they round to nothing.
    public func signedHours(_ duration: Duration) -> String {
        tenths(duration)
            .formatted(style.sign(strategy: .always(includingZero: false)))
            .replacing("-", with: "−")
    }

    /// Returns a rate in whole percent, without the unit.
    public func percent(_ rate: AttendanceRate) -> String {
        rate.percent.formatted(.number.locale(locale))
    }

    private func tenths(_ duration: Duration) -> Double {
        let seconds = Double(duration.components.seconds + Self.halfTenth)
        return (seconds / Double(Self.secondsInTenth)).rounded(.down) / Self.tenthsInHour
    }
}
