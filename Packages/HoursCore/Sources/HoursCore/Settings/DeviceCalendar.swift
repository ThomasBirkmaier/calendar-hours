/// A calendar as the device lists it.
public struct DeviceCalendar: Hashable, Sendable {
    /// The identifier on this device.
    public let id: CalendarID
    /// What the calendar has in common with the same calendar on another device.
    public let description: CalendarDescription

    /// Creates a calendar.
    public init(id: CalendarID, description: CalendarDescription) {
        self.id = id
        self.description = description
    }
}
