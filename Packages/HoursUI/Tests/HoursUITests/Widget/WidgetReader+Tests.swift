import Foundation
import HoursCore
import HoursDevice
import HoursScreen

@testable import HoursUI

extension WidgetReader {
    /// Creates a reader of even calendars at noon of a day.
    ///
    /// - Parameters:
    ///   - today: The day around which the calendars lie.
    ///   - access: The access to them.
    ///   - region: How the device writes numbers, dates and times.
    ///   - weeksBack: How many weeks before the present one somebody has just chosen, or nil.
    ///   - edit: Changes the settings that fit to them, or nil.
    /// - Throws: What the change throws.
    init(
        on today: Day,
        access: CalendarAccess = .granted,
        region: String = "en_GB",
        weeksBack: Int? = nil,
        _ edit: ((inout SettingsDocument) throws -> Void)? = nil,
    ) throws {
        var document = try EvenSource.settings(today: today)
        try edit?(&document)
        let settings = document
        let clock = DayClock(timeZone: .gmt)
        let noon = clock.start(of: today) + 43_200
        self.init(
            source: EvenSource(today: today, access: access),
            settings: { settings },
            choice: {
                weeksBack.map { weeks in
                    let present = Period(.week, containing: today)
                    return WeekChoice(present.advanced(by: -weeks), at: noon)
                }
            },
            now: { (noon, clock) },
            formats: Formats(locale: Locale(identifier: region)),
        )
    }
}
