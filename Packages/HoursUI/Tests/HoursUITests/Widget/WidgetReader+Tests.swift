import Foundation
import HoursCore
import HoursDevice
import HoursScreen

@testable import HoursUI

extension WidgetReader {
    /// Creates a reader of invented calendars at noon of a day.
    ///
    /// - Parameters:
    ///   - today: The day around which the calendars lie.
    ///   - access: The access to them.
    ///   - edit: Changes the settings that fit to them, or nil.
    /// - Throws: What the change throws.
    init(
        on today: Day,
        access: CalendarAccess = .granted,
        _ edit: ((inout SettingsDocument) throws -> Void)? = nil,
    ) throws {
        var document = try InventedSource.settings(today: today)
        try edit?(&document)
        let settings = document
        let clock = DayClock(timeZone: .gmt)
        let noon = clock.start(of: today) + 43_200
        self.init(
            source: InventedSource(today: today, access: access),
            settings: { settings },
            now: { (noon, clock) },
            formats: Formats(locale: Locale(identifier: "en_GB")),
        )
    }
}
