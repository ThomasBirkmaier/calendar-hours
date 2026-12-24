public import Foundation
import HoursCore

/// Writes dates with the words of the app, but in the order and with the digits of the device.
public struct DateFormat: Hashable, Sendable {
    private let locale: Locale
    /// Whether the day stands before the month, as in “19 Oct”.
    private let startsWithDay: Bool

    /// Creates the format for the locale of the device.
    public init(locale: Locale) {
        self.locale = locale
        let pattern = DateFormatter.dateFormat(fromTemplate: "MMMd", options: 0, locale: locale)
        startsWithDay = pattern?.hasPrefix("d") == true
    }

    /// Returns a whole number without marks between its digits, such as a day or a year.
    func number(_ number: Int) -> String {
        number.formatted(.number.grouping(.never).locale(locale))
    }

    /// Returns a date without its year, such as “19 Oct” or “Oct 19”.
    func date(_ day: Day) -> String {
        joined(number(day.numberInMonth), day.month)
    }

    /// Returns the first and the last of some days, such as “19 – 25 Oct” or “28 Sep – 4 Oct”.
    func dates(_ days: ClosedRange<Day>) -> String {
        let (first, last) = (days.lowerBound, days.upperBound)
        guard first.month == last.month else { return "\(date(first)) – \(date(last))" }
        let numbers = "\(number(first.numberInMonth)) – \(number(last.numberInMonth))"
        return joined(numbers, first.month)
    }

    private func joined(_ days: String, _ month: Month) -> String {
        startsWithDay ? "\(days) \(month.shortName)" : "\(month.shortName) \(days)"
    }
}
