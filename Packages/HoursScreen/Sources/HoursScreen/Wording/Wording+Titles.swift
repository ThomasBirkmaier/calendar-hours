extension Wording {
    /// The choice of titles for commutes, sick days and holidays.
    enum Titles {
        /// Stands for an event that the calendar holds without a title.
        static let noTitle = "No title"
        static let once = "once this year"
        static let weekdays = Counted(one: "weekday this year", many: "weekdays this year")
        /// Tells that all days of this year with the title lie at a weekend, where nothing is off.
        static let noWeekday = "no weekday this year"
        static let noneThisYear = "none this year"
        static let tickAll = "Tick all"
        static let clearAll = "Clear all"

        static let workFirst = "Choose the calendar of your work first."
        static let holidaysFirst = "Choose the calendar of the holidays first."
        static let noTimedEvents = "Your work calendar has no events yet."
        static let noAllDayEvents = "Your work calendar has no all-day events yet."
        static let noHolidays = "Your holiday calendar has no all-day events yet."

        static func times(_ number: String) -> String { "\(number) times this year" }
        static func from(_ count: String, _ start: String) -> String { "\(count), from \(start)" }
    }
}
