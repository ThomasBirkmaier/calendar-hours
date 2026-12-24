/// Names a calendar of the device.
public struct CalendarID: Hashable, Sendable {
    /// The identifier that the device gave the calendar.
    public let rawValue: String

    /// Creates the name from the identifier that the device gave the calendar.
    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}
