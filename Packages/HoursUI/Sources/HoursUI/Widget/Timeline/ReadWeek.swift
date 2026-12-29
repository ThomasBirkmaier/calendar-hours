import AppIntents
import Foundation
import HoursCore
import HoursScreen

/// Brings a week of the large widget onto its glass.
///
/// The system runs it after a tap, without the app, and then asks the widget for a new page.
struct ReadWeek: AppIntent {
    static let title: LocalizedStringResource = "Read a week"
    /// It means nothing outside the widget, so Shortcuts does not offer it.
    static let isDiscoverable = false

    /// The number of the week.
    @Parameter(title: "Week")
    var week: Int

    init() {
        // The system fills in the week.
    }

    /// Creates what a tap on a week does.
    init(_ week: Int) {
        self.week = week
    }

    func perform() -> some IntentResult {
        LookLog.note("perform start \(week)")
        defer { LookLog.note("perform end \(week)") }
        UserDefaults.shared.weekChoice = WeekChoice(Weeks.week(week), at: .now)
        return .result()
    }
}
