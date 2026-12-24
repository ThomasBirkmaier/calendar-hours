public import Foundation
public import HoursCore

/// When a widget changes what it shows, counted from the time at which it read the calendars.
///
/// The numbers of one reading last until the end of the next month. If the system does not let the
/// widget read again in time, it still moves on to the new week and the new month.
public struct WidgetSchedule: Hashable, Sendable {
    /// Two hours, after which the numbers of a widget count as old.
    private static let age: TimeInterval = 7_200
    /// Half an hour, as the system lets a widget read about 40 to 70 times a day.
    private static let timeBetweenReadings: TimeInterval = 1_800

    /// The days that the reading has to cover.
    public let days: ClosedRange<Day>
    /// The times at which the widget needs an entry, the first one being that of the reading.
    ///
    /// They are the start of the next day and of each week and month until the end of the next
    /// month, and the time from which the numbers are old. What an entry shows depends on its own
    /// day, `clock.day(of:)` of its time, and not on the day of the reading.
    public let entries: [Date]
    /// When the widget should read again.
    public let nextReading: Date
    /// From when on the widget shows the time of the reading, as its numbers are old.
    public let oldFrom: Date

    /// Creates the schedule for a reading at a time.
    ///
    /// - Parameters:
    ///   - time: When the calendars are read.
    ///   - clock: The clock of the time zone that the device is in.
    public init(readingAt time: Date, clock: DayClock) {
        let today = clock.day(of: time)
        let tomorrow = today.advanced(by: 1)
        let month = Period(.month, containing: today).days
        let last = Period(.month, containing: today).advanced(by: 1).days.upperBound
        let starts = (tomorrow...last)
            .filter { day in
                day == tomorrow || day.weekday == .monday || day.numberInMonth == 1
            }

        oldFrom = time + Self.age
        nextReading = time + Self.timeBetweenReadings
        entries = Set(starts.map(clock.start) + [time, oldFrom]).sorted()
        let first = min(month.lowerBound, Period(.week, containing: today).days.lowerBound)
        days = first...Period(.week, containing: last).days.upperBound
    }
}
