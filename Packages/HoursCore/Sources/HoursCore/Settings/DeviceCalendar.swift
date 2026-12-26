import Foundation

/// A calendar as the device lists it.
public struct DeviceCalendar: Hashable, Sendable {
    /// The identifier on this device.
    public let id: CalendarID
    /// What the calendar has in common with the same calendar on another device.
    public let description: CalendarDescription

    /// The title without what does not count in the alphabet: capital letters and accents.
    var sortedTitle: String {
        description.title
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// Creates a calendar.
    public init(id: CalendarID, description: CalendarDescription) {
        self.id = id
        self.description = description
    }
}
