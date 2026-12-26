import Foundation
import HoursCore

extension SettingsDocument {
    private static let garden = DeviceCalendar(
        id: CalendarID("garden"),
        description: CalendarDescription(title: "Garden", account: "Home"),
    )

    /// Whether “Garden” is left out on a device that has no other calendar.
    var leavesOutGarden: Bool { assignment.leftOut == [Self.garden.id] }

    private var assignment: CalendarAssignment {
        CalendarAssignment(self, calendars: [Self.garden])
    }

    /// Leaves “Garden” out on such a device.
    mutating func leaveOutGarden() {
        leaveOut(Self.garden, true, in: assignment, at: .now)
    }
}
