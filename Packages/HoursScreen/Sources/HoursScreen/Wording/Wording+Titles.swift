extension Wording {
    /// The choice of titles for commutes, sick days and holidays.
    enum Titles {
        /// Stands for an event that the calendar holds without a title.
        static let noTitle = "No title"
        static let once = "once"
        /// Tells that all days of this year with the title lie at a weekend, where nothing is off.
        static let noWeekday = "no weekday"
        static let noneThisYear = "none this year"
        static let tickAll = "Tick all"
        static let clearAll = "Clear all"

        /// Tells what a commute title does, as long as none is chosen.
        static let commutes =
            "Choose the titles of your commute. They don’t count as work, and a day with one is on "
            + "site."

        static let workFirst = "Choose your work calendar first."
        static let holidaysFirst = "Choose your holiday calendar first."
        static let noTimedEvents = "No events with a time yet"
        static let noAllDayEvents = "No all-day events yet"

        /// Returns how many weekdays there are, which are more than one.
        static func weekdays(_ number: String) -> String { "\(number) weekdays" }
        static func times(_ number: String) -> String { "\(number) times" }
        static func from(_ count: String, _ start: String) -> String { "\(count), from \(start)" }
    }
}
