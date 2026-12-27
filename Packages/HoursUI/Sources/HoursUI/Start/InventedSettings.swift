import Foundation
import HoursCore
import HoursDevice

/// What is set as the app starts with invented calendars.
enum InventedSettings: String {
    /// Everything that the invented calendars need.
    case complete
    /// Nothing, as at the first start.
    case empty
    /// The calendar with the vacation is not on this device any more.
    case missing

    /// Lets the vacation lie in a calendar that this device does not have, and in no other one.
    private static func replaceVacation(in settings: inout SettingsDocument) {
        let later = Date.distantPast.addingTimeInterval(1)
        for (calendar, role) in settings.assignedCalendars where role == .vacation {
            settings.assign(nil, to: calendar, at: later)
        }
        let gone = CalendarDescription(title: "Time off", account: "Calendar")
        settings.assign(.vacation, to: gone, at: later)
    }

    /// Returns what is set around a day.
    ///
    /// - Parameter today: The day around which the invented calendars lie.
    /// - Returns: The settings as they are kept.
    /// - Throws: `WeeklyTargetError` when the invented weekly target is not allowed.
    func document(today: Day) throws(WeeklyTargetError) -> SettingsDocument {
        guard self != .empty else { return SettingsDocument() }
        var settings = try InventedSource.settings(today: today)
        if self == .missing { Self.replaceVacation(in: &settings) }
        return settings
    }
}
