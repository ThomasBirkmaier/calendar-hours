import HoursUI
import SwiftUI

/// The app, which shows one session from its start to its end.
@main
struct CalendarHoursApp: App {
    @State
    private var session = Session.start()

    var body: some Scene {
        MainScene(session: session)
    }
}
