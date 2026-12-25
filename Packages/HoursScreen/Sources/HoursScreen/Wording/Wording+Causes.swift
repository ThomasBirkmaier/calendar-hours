import HoursCore

extension Wording {
    /// What is said instead of figures.
    enum Causes {
        static let noAccess = "No calendar access"
        static let whyAccess = "Hours are read from your calendars. Nothing is ever changed there."
        static let askForAccess = "Continue"
        static let openSettings = "Open Settings"
        static let noWorkCalendar = "Which calendar is for work?"
        static let choose = "Choose"

        /// Tells that calendars are missing, as far as nobody asks which ones.
        static func missing(_ count: Int) -> String {
            count == 1 ? "Calendar missing" : "Calendars missing"
        }

        /// Tells that calendars are missing, with their names, of which two can be the same.
        static func missing(_ count: Int, _ names: [String]) -> String {
            "\(missing(count)): \(list(names))"
        }

        /// Tells that calendars are missing, by the role that each of them has, and names the role
        /// when all have the same one.
        static func missing(_ roles: [CalendarRole]) -> String {
            let missing = missing(roles.count)
            guard Set(roles).count == 1, let role = roles.first else { return missing }
            return "\(kind(of: role)) \(missing.lowercased())"
        }

        private static func kind(of role: CalendarRole) -> String {
            switch role {
            case .work: "Work"
            case .vacation: "Vacation"
            case .holidays: "Holiday"
            case .commute: "Commute"
            }
        }
    }
}
