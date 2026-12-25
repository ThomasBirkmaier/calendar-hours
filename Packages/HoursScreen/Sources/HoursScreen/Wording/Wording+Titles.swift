extension Wording {
    /// The choice of titles for sick days and holidays.
    enum Titles {
        /// Stands for an event that the calendar holds without a title.
        static let noTitle = "No title"
        /// Tells that all days of this year with the title lie at a weekend, where nothing is off.
        static let noWeekday = "no weekday"
        static let noneThisYear = "none this year"
        static let tickAll = "Tick all"
        static let clearAll = "Clear all"

        static let workFirst = "Choose your work calendar first."
        static let holidaysFirst = "Choose your holiday calendar first."
        static let noAllDayEvents = "No all-day events yet"

        /// Returns how many weekdays there are, which are more than one.
        static func weekdays(_ number: String) -> String { "\(number) weekdays" }
    }
}
