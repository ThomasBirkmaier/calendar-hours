extension Wording {
    /// What is said instead of figures.
    enum Causes {
        static let noAccess = "No calendar access"
        static let whyAccess = "Hours are read from your calendars. Nothing is ever changed there."
        static let askForAccess = "Continue"
        static let openSettings = "Open Settings"
        static let noWorkCalendar = "Which calendar holds your work?"
        static let choose = "Choose"
        static let chooseAnother = "Choose another"

        static func missing(_ calendars: [String]) -> String {
            "\(list(calendars)) \(calendars.count == 1 ? "calendar" : "calendars") missing"
        }
    }
}
