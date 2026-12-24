public import Foundation

/// What a widget shows and when, planned at the time at which it reads the calendars.
///
/// The figures of one reading last until the end of the next month. If the system does not let the
/// widget read again in time, it still moves on to the new week, the new month and the new year,
/// and after the next month it shows no figure instead of an old one.
public struct WidgetSchedule: Hashable, Sendable {
    /// What a widget shows from a time on, until the next entry.
    public struct Entry: Hashable, Sendable {
        /// From when on the widget shows it.
        public let date: Date
        /// The day whose week, month and year it shows, or nil when the figures do not last so
        /// long.
        ///
        /// The reading covers all three.
        public let day: Day?
        /// Whether the figures are old, so that the widget shows the time of the reading.
        public let isOld: Bool
    }

    /// Two hours, after which the figures of a widget count as old.
    private static let age: TimeInterval = 7_200
    /// Half an hour, as the system lets a widget read about 40 to 70 times a day.
    private static let timeBetweenReadings: TimeInterval = 1_800

    /// The days that the reading has to cover: the current year, in December also the next one, and
    /// the weeks that reach beyond them.
    public let days: ClosedRange<Day>
    /// What the widget shows, the first entry from the time of the reading on.
    ///
    /// An entry follows for the time from which the figures are old, for the next day, for each new
    /// week and month, and for the day from which on there is no figure.
    public let entries: [Entry]
    /// When the widget should read again.
    public let nextReading: Date

    /// Creates the schedule for a reading at a time.
    ///
    /// - Parameters:
    ///   - time: When the calendars are read.
    ///   - clock: The clock of the time zone that the device is in.
    public init(readingAt time: Date, clock: DayClock) {
        let today = clock.day(of: time)
        let last = today.month.advanced(by: 1).days.upperBound
        let starting = Period.Unit.allCases.map { Period($0, containing: today).days.lowerBound }
        let ending = Period.Unit.allCases.map { Period($0, containing: last).days.upperBound }
        days = starting.reduce(today, min)...ending.reduce(last, max)

        let tomorrow = today.advanced(by: 1)
        let starts = (tomorrow...last.advanced(by: 1))
            .filter { day in
                day == tomorrow || day.weekday == .monday || day.numberInMonth == 1
            }
        let oldFrom = time + Self.age
        nextReading = time + Self.timeBetweenReadings
        entries = Set(starts.map(clock.start) + [time, oldFrom]).sorted()
            .map { date in
                let day = clock.day(of: date)
                return Entry(date: date, day: day > last ? nil : day, isOld: date >= oldFrom)
            }
    }
}
