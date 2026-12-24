import HoursDevice
import HoursUI
import SwiftUI

/// The app, which hands the calendars of the device to its views.
@main
struct CalendarHoursApp: App {
    var body: some Scene {
        MainScene {
            RootView(source: EventKitSource.shared)
        }
    }
}
