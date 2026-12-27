extension Wording {
    /// The widgets and the age of their figures.
    enum Widgets {
        static let noAccess = "No access"
        static let workNotChosen = "Work calendar not chosen"
        static let noWorkCalendar = "No work calendar"
        static let outdated = "Open the app to refresh"
        static let outdatedShort = "Open app"
        /// Stands before the present week as long as another one is read.
        static let now = "Now"
        /// Stands behind the name of a month and below its attendance rate.
        static let onSite = "on site"

        /// Returns target hours that stand by themselves, such as “Target 151.2”.
        static func target(_ hours: String) -> String { "Target \(hours)" }
        static func asOf(_ time: String) -> String { "As of \(time)" }
    }
}
