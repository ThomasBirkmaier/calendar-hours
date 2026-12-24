extension Wording {
    /// What is set, in sentences whose tapped words change it.
    enum Settings {
        static let work = "Work is in"
        static let vacation = "Days off are in"
        static let plus = "plus"
        static let from = "from"
        /// Stands where no calendar with holidays is chosen, so that there are no days to choose.
        static let holidays = "plus holidays from"
        static let sickness = "and days called"
        static let commute = "On site when I see"
        static let aWeek = "a week"
        static let goal = "Goal on site is"
        static let aMonth = "a month"

        static let noCalendar = "no calendar"
        static let nothing = "nothing"
        static let noDays = "no days"
        static let oneDay = "1 day"
        /// Stands as long as nobody knows how many days they are.
        static let someDays = "days"
        static let noTarget = "No weekly target"
        static let noGoal = "off"

        static let spokenSickness = "Days off are days called"

        static let done = "Done"
        static let start = "Start"
        static let found = "Found in your calendars. Tap to change."
        static let nothingFound = "Tap to choose your calendars."

        static func both(_ one: String, _ other: String) -> String { "\(one) and \(other)" }
        static func either(_ one: String, _ other: String) -> String { "\(one) or \(other)" }
        static func more(_ number: String) -> String { "\(number) more" }
        static func days(_ number: String) -> String { "\(number) days" }
        static func since(_ month: String) -> String { "\(aWeek) since \(month)" }
        static func from(_ month: String) -> String { "\(aWeek) from \(month)" }

        static func spoken(_ words: String, _ word: String) -> String { "\(words) \(word)" }
        static func spokenHolidays(_ calendars: String) -> String {
            "Holidays are in \(calendars)"
        }
        static func spokenDaysOff(_ days: String, _ calendars: String) -> String {
            "Days off are \(days) from \(calendars)"
        }
        static func spokenMissing(_ sentence: String) -> String { "\(sentence), missing" }
    }
}
