import HoursCore

extension Wording {
    /// The choice of the calendars and what speaks for each one.
    enum Calendars {
        static let noCalendars = "This device has no calendars."
        static let missing = "missing"
        static let suggested = "suggested"
        static let oneFullDay = "1 full day this year"

        static func hoursAWeek(_ hours: String) -> String { "\(hours) a week" }
        static func fullDays(_ number: String) -> String { "\(number) full days this year" }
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
