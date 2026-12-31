import Foundation
import HoursCore
import HoursDevice
import HoursScreen

extension WidgetReader {
    /// The reader of the calendars and the settings of this device.
    ///
    /// It changes nothing, neither here nor on another device.
    static var device: Self {
        Self(
            source: EventKitSource.shared,
            settings: {
                SettingsDocument(
                    device: UserDefaults.shared,
                    account: NSUbiquitousKeyValueStore.default,
                )
            },
            choice: { UserDefaults.shared.weekChoice(in: $0) },
            now: { (.now, DayClock(timeZone: .current)) },
            formats: Formats(locale: .current),
        )
    }
}
