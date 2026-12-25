public import Foundation
import HoursCore

/// How the device writes numbers, dates and times of day.
public struct Formats: Hashable, Sendable {
    let hours: HoursFormat
    let dates: DateFormat
    let times: TimeFormat

    private let percents: IntegerFormatStyle<Int>.Percent
    /// The hours as VoiceOver speaks them, when it is a single one.
    private let one: String

    /// Creates the formats for the locale of the device.
    public init(locale: Locale) {
        hours = HoursFormat(locale: locale)
        dates = DateFormat(locale: locale)
        times = TimeFormat(locale: locale)
        percents = .percent.locale(locale)
        one = hours.hours(.hours(1))
    }

    /// Returns the figures of a period as they are shown.
    func report(_ summary: HoursSummary) -> ReportText {
        ReportText(summary, format: hours)
    }

    /// Returns the hours of a part of a month or a year.
    ///
    /// The months of a year stand side by side in whole hours.
    func hours(ofPartOf period: Period, _ duration: Duration) -> String {
        period.unit == .year ? hours.wholeHours(duration) : hours.hours(duration)
    }

    /// Returns a rate or a goal in whole percent with its sign, such as “60%”.
    func percent(_ number: Int) -> String { number.formatted(percents) }

    /// Returns hours that are shown as a text as VoiceOver speaks them, such as “37.5 hours” or
    /// “1 hour”.
    func spoken(hours text: String) -> String {
        Wording.Hours.counted.text(text, isOne: text == one)
    }

    /// Returns a number with its words, such as “1 more day” or “3 more days”.
    func count(_ count: Int, _ words: Wording.Counted) -> String {
        words.text(dates.number(count), isOne: count == 1)
    }
}
