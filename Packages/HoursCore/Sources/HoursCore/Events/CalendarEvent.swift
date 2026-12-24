public import Foundation

/// An event of a device calendar, with only what the evaluation needs.
public struct CalendarEvent: Hashable, Sendable {
    /// When an event takes place.
    public enum Time: Hashable, Sendable {
        /// From a start time to an end time.
        case timed(DateInterval)
        /// On whole days.
        case allDay(ClosedRange<Day>)

        /// Creates the time from a start to an end; an end before the start counts as the start.
        public init(from start: Date, to end: Date) {
            self = .timed(DateInterval(start: start, end: max(start, end)))
        }

        /// Creates the time from a first to a last day; a last day before the first one counts as
        /// the first one.
        public init(from first: Day, to last: Day) {
            self = .allDay(first...max(first, last))
        }
    }

    /// The calendar that holds the event.
    public let calendar: CalendarID
    /// The title of the event.
    public let title: EventTitle
    /// When the event takes place.
    public let time: Time

    /// Whether the event takes whole days.
    var isAllDay: Bool {
        if case .allDay = time { true } else { false }
    }

    /// Creates an event.
    public init(calendar: CalendarID, title: EventTitle, time: Time) {
        self.calendar = calendar
        self.title = title
        self.time = time
    }

    /// Returns the days that the event touches with more than its end.
    func days(by clock: DayClock) -> ClosedRange<Day> {
        switch time {
        case .timed(let interval): clock.days(in: interval)
        case .allDay(let days): days
        }
    }
}
