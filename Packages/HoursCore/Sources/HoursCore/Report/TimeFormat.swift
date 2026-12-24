public import Foundation

/// Writes times of day as the device does, such as “07:15” or “7:15 AM”.
public struct TimeFormat: Hashable, Sendable {
    private let locale: Locale
    /// What the region writes before an hour of one digit: a zero or nothing.
    private let beforeOneDigit: String

    /// Creates the format for the locale of the device, which also says whether a day has twice
    /// twelve hours.
    public init(locale: Locale) {
        self.locale = locale
        let pattern = DateFormatter.dateFormat(fromTemplate: "jmm", options: 0, locale: locale)
        beforeOneDigit =
            pattern?.lowercased().contains("hh") == true
            ? 0.formatted(.number.locale(locale)) : ""
    }

    /// Returns the time of day at a moment, in the time zone of a clock.
    public func time(_ moment: Date, clock: DayClock) -> String {
        var style = Date.FormatStyle(date: .omitted, time: .shortened)
        style.locale = locale
        style.timeZone = clock.timeZone
        let time = moment.formatted(style)
        // The style never writes the zero, whatever the region does.
        return time.prefix(while: \.isNumber).count == 1 ? beforeOneDigit + time : time
    }
}
