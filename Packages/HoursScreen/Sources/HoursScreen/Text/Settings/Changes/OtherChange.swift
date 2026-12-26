import Foundation
import HoursCore

/// Another answer to whether an other calendar is shown.
public struct OtherChange: Hashable, Sendable {
    /// The calendar.
    let calendar: DeviceCalendar
    /// All calendars of the device, which tell the calendar from its namesakes.
    let calendars: [DeviceCalendar]
    /// Whether the calendar is left out from now on.
    let isLeftOut: Bool

    /// Makes the change under every name by which the settings leave the calendar out.
    func apply(to settings: inout SettingsDocument, at time: Date) {
        let assignment = CalendarAssignment(settings, calendars: calendars)
        settings.leaveOut(calendar, isLeftOut, in: assignment, at: time)
    }
}
