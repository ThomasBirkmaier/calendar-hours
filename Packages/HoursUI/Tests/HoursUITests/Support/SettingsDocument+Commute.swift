import Foundation
import HoursCore

extension SettingsDocument {
    /// Selects the only title of the even calendars that stands for a commute, or clears it.
    ///
    /// Without it, days on site are not used.
    mutating func countDaysOnSite(_ isCounted: Bool) {
        let title = EventTitle("Office commute")
        select(title, in: .commute, isSelected: isCounted, at: .now)
    }
}
