import Foundation
import HoursCore

/// Another role for a calendar of the device.
public struct RoleChange: Hashable, Sendable {
    /// The new role, or nil for none.
    let role: CalendarRole?
    /// The calendar.
    let calendar: DeviceCalendar
    /// All calendars of the device, which tell the calendar from its namesakes.
    let calendars: [DeviceCalendar]

    /// Makes the change under every name that the settings know the calendar by.
    func apply(to settings: inout SettingsDocument, at time: Date) {
        let assignment = CalendarAssignment(settings, calendars: calendars)
        settings.assign(role, to: calendar, in: assignment, at: time)
    }
}
