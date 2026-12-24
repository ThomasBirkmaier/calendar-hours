/// The events that a store found, with the calendars that hold them.
public struct FoundEvents: Sendable {
    /// The events, each one once.
    let events: [CalendarEvent]
    /// The calendars of these events, whether the store lists them or not.
    let calendars: Set<DeviceCalendar>

    /// Creates the answer to a question for events.
    public init(_ events: [CalendarEvent], in calendars: Set<DeviceCalendar>) {
        self.events = events
        self.calendars = calendars
    }
}
