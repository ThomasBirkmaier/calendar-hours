import Foundation
import HoursCore
import HoursDevice
import HoursScreen

extension WidgetReader {
    /// Scratch: the reader of the invented calendars on an invented afternoon.
    ///
    /// The choice of a week is the real one, from the storage that the app and its widgets share.
    static var device: Self {
        let day = InventedAfternoon.day
        return Self(
            source: InventedSource(today: day),
            settings: {
                (try? InventedSettings.complete.document(today: day)) ?? SettingsDocument()
            },
            choice: { widget in
                UserDefaults.shared.weekChoice(in: widget)
                    .map { choice in
                        WeekChoice(choice.week, at: choice.time + InventedAfternoon.ahead)
                    }
            },
            now: { (Date.now + InventedAfternoon.ahead, InventedAfternoon.clock) },
            formats: Formats(locale: Locale(identifier: "en_GB")),
        )
    }
}
