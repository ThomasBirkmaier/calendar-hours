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
        /// Stands where no title says that a day is on site.
        static let daysOnSite = "Days on site are"
        static let aWeek = "a week"
        static let goal = "Goal on site is"
        static let aMonth = "a month"

        /// Marks what the app has found and nobody has confirmed.
        static let suggested = "suggested"
        static let noCalendar = "no calendar"
        static let noTitle = "choose a title"
        static let notCounted = "not counted"
        static let noDays = "no days"
        static let days = Counted(one: "day", many: "days")
        /// Stands as long as nobody knows how many days they are.
        static let someDays = "days"
        static let noTarget = "No weekly target"
        static let noGoal = "off"

        static let spokenNoDays = "No days"
        static let spokenSomeDays = "Days"
        static let spokenSickness = "Days off are days called"
        static let spokenNoSickness = "Choose a title for sick days"

        static let found = "Found in your calendars. Choose a word to change it."
        static let nothingFound = "Choose your calendars."

        static func both(_ one: String, _ other: String) -> String { "\(one) and \(other)" }
        static func either(_ one: String, _ other: String) -> String { "\(one) or \(other)" }
        static func more(_ number: String) -> String { "\(number) more" }
        static func since(_ month: String) -> String { "\(aWeek) since \(month)" }
        static func from(_ month: String) -> String { "\(aWeek) from \(month)" }

        static func spoken(_ words: String, _ word: String) -> String { "\(words) \(word)" }
        static func spokenHolidays(_ calendars: String) -> String {
            "Holidays are in \(calendars)"
        }
        static func spokenDaysOff(_ days: String, _ calendars: String) -> String {
            "\(days) off from \(calendars)"
        }
        static func spokenMissing(_ sentence: String) -> String { "\(sentence), missing" }
    }
}
