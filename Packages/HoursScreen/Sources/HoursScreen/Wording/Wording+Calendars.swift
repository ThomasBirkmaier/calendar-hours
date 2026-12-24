import HoursCore

extension Wording {
    /// The choice of the calendars and what speaks for each one.
    enum Calendars {
        static let noCalendars = "This device has no calendars."
        /// Stands for a calendar that the device holds without a name.
        static let noName = "No name"
        static let missing = "missing"
        static let fullDays = Counted(one: "full day this year", many: "full days this year")

        static func hoursAWeek(_ hours: String) -> String { "\(hours) a week" }
        /// Tells that a calendar has another role, which it would lose.
        static func used(for role: CalendarRole) -> String {
            switch role {
            case .work: "used for work"
            case .vacation: "used for vacation"
            case .holidays: "used for holidays"
            }
        }
    }
}
