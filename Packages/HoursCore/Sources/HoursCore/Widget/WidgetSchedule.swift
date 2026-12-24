public import Foundation

/// What a widget shows and when, planned at the time at which it reads the calendars.
///
/// The figures of one reading last until the end of the next month. If the system does not let the
/// widget read again in time, it still moves on to the new week and the new month, and after the
/// last day that was read it shows no figure instead of an old one.
public struct WidgetSchedule: Hashable, Sendable {
    /// What a widget shows from a time on, until the next entry.
    public struct Entry: Hashable, Sendable {
        /// From when on the widget shows it.
        public let date: Date
        /// The week whose figures it shows, or nil when the reading does not cover it.
        public let week: Period?
        /// The month whose figures it shows, or nil when the reading does not cover it.
        public let month: Period?
        /// Whether the figures are old, so that the widget shows the time of the reading.
        public let isOld: Bool

        init(at date: Date, on day: Day, of days: ClosedRange<Day>, isOld: Bool) {
            func covered(_ unit: Period.Unit) -> Period? {
                let period = Period(unit, containing: day)
                return days.contains(period.days.upperBound) ? period : nil
            }
            self.date = date
            self.isOld = isOld
            week = covered(.week)
            month = covered(.month)
        }
    }

    /// Two hours, after which the figures of a widget count as old.
    private static let age: TimeInterval = 7_200
    /// Half an hour, as the system lets a widget read about 40 to 70 times a day.
    private static let timeBetweenReadings: TimeInterval = 1_800

    /// The days that the reading has to cover.
    public let days: ClosedRange<Day>
    /// What the widget shows, the first entry from the time of the reading on.
    ///
    /// An entry follows for the time from which the figures are old, for the next day, for each new
    /// week and month, and for the day after the last one that was read.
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
        let month = Period(.month, containing: today)
        let week = Period(.week, containing: today)
        let lastWeek = Period(.week, containing: month.advanced(by: 1).days.upperBound)
        let first = min(month.days.lowerBound, week.days.lowerBound)
        let covered = first...lastWeek.days.upperBound

        let tomorrow = today.advanced(by: 1)
        let starts = (tomorrow...covered.upperBound.advanced(by: 1))
            .filter { day in
                day == tomorrow || day.weekday == .monday || day.numberInMonth == 1
            }
        let oldFrom = time + Self.age
        days = covered
        nextReading = time + Self.timeBetweenReadings
        entries = Set(starts.map(clock.start) + [time, oldFrom]).sorted()
            .map { date in
                Entry(at: date, on: clock.day(of: date), of: covered, isOld: date >= oldFrom)
            }
    }
}
