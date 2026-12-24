public import Foundation

/// Tells which day a moment belongs to in a time zone, and when a day starts there.
public struct DayClock: Hashable, Sendable {
    private static let secondsInDay: TimeInterval = 86_400
    private static let halfDay: TimeInterval = 43_200
    private static let referenceYear = 2_001
    /// The day from which dates count their seconds.
    private static let reference = Day(1, in: Month(1, of: referenceYear))

    private let calendar: Calendar

    /// The time zone in which the days start.
    ///
    /// Times and dates that belong to these days are written in it. In another one, the start of a
    /// Monday can read as a Sunday.
    public var timeZone: TimeZone {
        calendar.timeZone
    }

    /// Creates a clock for a time zone.
    public init(timeZone: TimeZone) {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = timeZone
        calendar = gregorian
    }

    /// Returns the day that a moment belongs to.
    public func day(of moment: Date) -> Day {
        let offset = TimeInterval(calendar.timeZone.secondsFromGMT(for: moment))
        let seconds = moment.timeIntervalSinceReferenceDate + offset
        return Self.reference.advanced(by: Int((seconds / Self.secondsInDay).rounded(.down)))
    }

    /// Returns the moment at which a day starts, which is not midnight where the clocks skip it.
    public func start(of day: Day) -> Date {
        let days = TimeInterval(Self.reference.distance(to: day))
        let noon = Date(timeIntervalSinceReferenceDate: days * Self.secondsInDay + Self.halfDay)
        let offset = TimeInterval(calendar.timeZone.secondsFromGMT(for: noon))
        return calendar.startOfDay(for: noon - offset)
    }

    /// Returns the time from the start of a day to the start of the next one.
    ///
    /// It lasts 23 or 25 hours when the clocks change on that day.
    public func interval(of day: Day) -> DateInterval {
        interval(of: day...day)
    }

    /// Returns the time from the start of the first of some days to the end of the last one.
    public func interval(of days: ClosedRange<Day>) -> DateInterval {
        let start = start(of: days.lowerBound)
        let end = self.start(of: days.upperBound.advanced(by: 1))
        return DateInterval(start: start, end: max(start, end))
    }

    /// Returns all days that an interval touches with more than its end.
    public func days(in interval: DateInterval) -> ClosedRange<Day> {
        let first = day(of: interval.start)
        let last = day(of: interval.end)
        guard first < last else { return first...first }
        let endsAtDayStart = start(of: last) == interval.end
        return first...(endsAtDayStart ? last.advanced(by: -1) : last)
    }
}
