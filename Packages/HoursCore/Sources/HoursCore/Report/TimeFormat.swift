public import Foundation

/// Writes times of day as the device does, such as “13:00” or “1:00 PM”.
public struct TimeFormat: Hashable, Sendable {
    private let locale: Locale

    /// Creates the format for the locale of the device, which also says whether a day has twice
    /// twelve hours.
    public init(locale: Locale) {
        self.locale = locale
    }

    /// Returns the time of day at a moment, in the time zone of a clock.
    public func time(_ moment: Date, clock: DayClock) -> String {
        var style = Date.FormatStyle(date: .omitted, time: .shortened)
        style.locale = locale
        style.timeZone = clock.timeZone
        return moment.formatted(style)
    }
}
