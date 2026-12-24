import Foundation
import HoursCore

/// Writes dates with the words of the app, but in the order and with the digits of the device.
struct DateFormat: Hashable {
    private let locale: Locale
    /// Whether the day stands before the month, as in “19 Oct”.
    private let startsWithDay: Bool

    /// Creates the format for the locale of the device.
    init(locale: Locale) {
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
        joined(number(day.numberInMonth), day.month.shortName)
    }

    /// Returns the first and the last of some days, such as “19 – 25 Oct” or “28 Sep – 4 Oct”.
    func dates(_ days: ClosedRange<Day>) -> String {
        range(days, Wording.Dates.range, date, \.shortName)
    }

    /// Returns a date as VoiceOver speaks it, such as “19 October” or “October 19”.
    func spoken(_ day: Day) -> String {
        joined(number(day.numberInMonth), day.month.name)
    }

    /// Returns the first and the last of some days as VoiceOver speaks them, such as
    /// “19 to 25 October”.
    func spoken(_ days: ClosedRange<Day>) -> String {
        range(days, Wording.Dates.spokenRange, spoken, \.name)
    }

    /// Returns the bounds of some days and names a month that both lie in only once.
    private func range(
        _ days: ClosedRange<Day>,
        _ words: (String, String) -> String,
        _ date: (Day) -> String,
        _ name: (Month) -> String,
    ) -> String {
        let (first, last) = (days.lowerBound, days.upperBound)
        guard first.month == last.month else { return words(date(first), date(last)) }
        return joined(
            words(number(first.numberInMonth), number(last.numberInMonth)),
            name(first.month),
        )
    }

    private func joined(_ days: String, _ month: String) -> String {
        startsWithDay ? "\(days) \(month)" : "\(month) \(days)"
    }
}
