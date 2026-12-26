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
        static let commutes = "Commutes are in"
        /// Stands where no calendar says which days are on site.
        static let daysOnSite = "Days on site are"
        static let aWeek = "a week"
        static let goal = "Goal on site is"
        static let aMonth = "a month"
        static let othersShown = "other calendars shown"

        static let noCalendar = "no calendar"
        static let noTitle = "nothing"
        static let notCounted = "not counted"
        /// Stands as long as nobody knows how many days they are.
        static let someDays = "days"
        /// Stands as long as nobody has said which holidays are off.
        static let openDays = "which days?"
        static let noTarget = "No weekly target"
        static let noGoal = "off"
        static let allOthers = "All"
        static let noOthers = "No"
        /// Stands as long as nobody knows how many calendars there are.
        static let someOthers = "Some"

        static let spokenSomeDays = "Days"
        static let spokenSickness = "Days off are days called"
        static let spokenNoSickness = "No title for sick days"

        static let found = "Found in your calendars. Please check."
        static let nothingFound = "Choose your calendars."

        static let privacyPolicy = "Privacy policy"
        static let delete = "Delete all settings"
        static let deletionTitle = "Delete all settings?"
        static let deletionText =
            "This applies to all your devices and can’t be undone. Your calendars stay as they are."
        static let cancelDeletion = "Cancel"
        static let confirmDeletion = "Delete"

        static func both(_ one: String, _ other: String) -> String { "\(one) and \(other)" }
        static func either(_ one: String, _ other: String) -> String { "\(one) or \(other)" }
        static func more(_ number: String) -> String { "\(number) more" }
        static func some(_ shown: String, of all: String) -> String { "\(shown) of \(all)" }
        static func since(_ month: String) -> String { "\(aWeek) since \(month)" }

        static func spoken(_ words: String, _ word: String) -> String { "\(words) \(word)" }
        static func spokenHolidays(_ calendars: String) -> String {
            "Holidays are in \(calendars)"
        }
        static func spokenDaysOff(_ days: String, _ calendars: String) -> String {
            "\(days) off from \(calendars)"
        }
        static func spokenOpenDays(_ calendars: String) -> String {
            "Which days from \(calendars) are off?"
        }
        static func spokenMissing(_ sentence: String) -> String { "\(sentence), missing" }
    }
}
