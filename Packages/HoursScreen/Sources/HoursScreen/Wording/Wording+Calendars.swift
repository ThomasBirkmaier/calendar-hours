import HoursCore

extension Wording {
    /// The choice of the calendars and what speaks for each one.
    enum Calendars {
        static let noCalendars = "This device has no calendars."
        /// Tells that every calendar has another role.
        static let allInUse = "All calendars are in use."
        /// Stands for the choice of no calendar.
        static let noCalendar = "None"
        /// Stands for a calendar that the device holds without a name.
        static let noName = "No name"
        static let missing = "missing"
        static let fullDays = Counted(one: "full day", many: "full days")

        static func hoursAWeek(_ hours: String) -> String { "\(hours) a week" }

        /// Returns the word for all calendars with a role, such as “Work”.
        static func kind(of role: CalendarRole) -> String {
            switch role {
            case .work: "Work"
            case .vacation: "Vacation"
            case .holidays: "Holiday"
            }
        }
    }
}
