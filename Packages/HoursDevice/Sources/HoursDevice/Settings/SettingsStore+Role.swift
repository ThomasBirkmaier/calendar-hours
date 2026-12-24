import Foundation
public import HoursCore

extension SettingsStore {
    /// Gives a calendar of the device a role, or takes its role away with nil.
    ///
    /// Another device can have chosen the same calendar under another name, and that choice has to
    /// go as well. It can have arrived after the last reading, whose assignment does not know it.
    /// So the assignment is made here, from everything that has reached this device.
    ///
    /// - Parameters:
    ///   - role: The new role, or nil for none.
    ///   - calendar: The calendar.
    ///   - calendars: All calendars of the device, among them the one with the role.
    /// - Throws: `EncodingError` when the settings cannot be written.
    public func assign(
        _ role: CalendarRole?,
        to calendar: DeviceCalendar,
        among calendars: [DeviceCalendar],
    ) throws {
        try change { settings in
            let assignment = CalendarAssignment(settings, calendars: calendars)
            settings.assign(role, to: calendar, in: assignment, at: .now)
        }
    }
}
