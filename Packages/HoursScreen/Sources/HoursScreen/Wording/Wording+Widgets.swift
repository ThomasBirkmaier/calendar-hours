extension Wording {
    /// The widgets and the age of their figures.
    enum Widgets {
        static let noAccess = "No access"
        static let workNotChosen = "Work calendar not chosen"
        static let noWorkCalendar = "No work calendar"
        static let outdated = "Open the app to refresh"
        static let outdatedShort = "Open app"

        static func asOf(_ time: String) -> String { "As of \(time)" }
    }
}
