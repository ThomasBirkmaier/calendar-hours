public import Foundation

/// An event of a device calendar, with only what the evaluation needs.
public struct CalendarEvent: Hashable, Sendable {
    /// When an event takes place.
    public enum Time: Hashable, Sendable {
        /// From a start time to an end time.
        case timed(DateInterval)
        /// On whole days.
        case allDay(ClosedRange<Day>)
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
}
