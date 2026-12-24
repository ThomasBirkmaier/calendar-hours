extension Wording {
    /// The choice of titles for commutes, sick days and holidays.
    enum Titles {
        /// Stands for events that the calendar holds without a title.
        static let noTitle = "No title"
        static let once = "once"
        /// Tells that a title is selected although no event has it any more.
        static let noEvents = "no events"
        static let oneDayThisYear = "1 day this year"
        static let noneThisYear = "none this year"
        static let tickAll = "Tick all"
        static let clearAll = "Clear all"

        static let workFirst = "Choose the calendar of your work first."
        static let holidaysFirst = "Choose the calendar of the holidays first."
        static let noTimedEvents = "Your work calendar has no events yet."
        static let noAllDayEvents = "Your work calendar has no all-day events yet."
        static let noHolidays = "Your holiday calendar has no all-day events yet."

        static func times(_ number: String) -> String { "\(number) times" }
        static func from(_ count: String, _ start: String) -> String { "\(count), from \(start)" }
        static func daysThisYear(_ number: String) -> String { "\(number) days this year" }
        static func day(_ weekday: String, _ date: String) -> String { "\(weekday) \(date)" }
        static func spokenDay(_ weekday: String, _ date: String) -> String {
            "\(weekday), \(date)"
        }
    }
}
