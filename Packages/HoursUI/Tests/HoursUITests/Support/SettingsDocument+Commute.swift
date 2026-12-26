import Foundation
import HoursCore

extension SettingsDocument {
    /// Gives the commute calendar of the even calendars its role, or takes it away.
    ///
    /// Without it, days on site are not used.
    mutating func countDaysOnSite(_ isCounted: Bool) {
        assign(isCounted ? .commute : nil, to: EvenCalendar.commute.description, at: .now)
    }
}
