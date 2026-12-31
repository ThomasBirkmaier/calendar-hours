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
    /// The widget that was tapped, by its name.
    @Parameter(title: "Widget")
    var widget: String

    init() {
        // The system fills in the week and the widget.
    }

    /// Creates what a tap on a week does in a widget.
    init(_ week: Int, in widget: WeekChooser) {
        self.week = week
        self.widget = widget.rawValue
    }

    func perform() -> some IntentResult {
        LookLog.note("perform start \(week)")
        defer { LookLog.note("perform end \(week)") }
        if let chooser = WeekChooser(rawValue: widget) {
            UserDefaults.shared.keep(WeekChoice(Weeks.week(week), at: .now), in: chooser)
        }
        return .result()
    }
}
