extension Wording {
    /// The choice of titles for commutes, sick days and holidays.
    enum Titles {
        /// Stands for an event that the calendar holds without a title.
        static let noTitle = "No title"
        static let once = "once"
        static let weekdays = Counted(one: "weekday this year", many: "weekdays this year")
        /// Tells that all days of this year with the title lie at a weekend, where nothing is off.
        static let noWeekday = "no weekday this year"
        static let noneThisYear = "none this year"
        static let tickAll = "Tick all"
        static let clearAll = "Clear all"

        /// Tells what a commute title does, as long as none is chosen.
        static let commutes =
            "Choose the titles of your commute. They don’t count as work, and a day with one is on "
            + "site."

        static let workFirst = "Choose your work calendar first."
        static let holidaysFirst = "Choose your holiday calendar first."
        static let noTimedEvents = "Your work calendar has no events with a time yet."
        static let noAllDayEvents = "Your work calendar has no all-day events yet."
        static let noHolidays = "Your holiday calendar has no all-day events yet."

        static func times(_ number: String) -> String { "\(number) times" }
        static func thisYear(_ count: String) -> String { "\(count) this year" }
        static func from(_ count: String, _ start: String) -> String { "\(count), from \(start)" }
    }
}
