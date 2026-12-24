import HoursCore

extension Wording {
    /// The names of days, weeks and months.
    enum Dates {
        static let thisWeek = "This week"
        static let months = [
            "January", "February", "March", "April", "May", "June", "July", "August", "September",
            "October", "November", "December",
        ]
        static let weekdays = [
            "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday",
        ]

        private static let shortLength = 3

        static func week(_ number: String) -> String { "Week \(number)" }
        /// Returns a date behind its weekday, such as “Mon 12 Oct”.
        static func date(_ weekday: String, _ date: String) -> String { "\(weekday) \(date)" }
        static func month(_ name: String, _ year: String) -> String { "\(name) \(year)" }
        /// Returns the first three letters of a month or a weekday, such as “Oct” or “Mon”.
        static func short(_ name: String) -> String { String(name.prefix(shortLength)) }
        static func range(_ first: String, _ last: String) -> String { "\(first) – \(last)" }
        static func spokenRange(_ first: String, _ last: String) -> String {
            "\(first) to \(last)"
        }
    }
}

extension Month {
    /// The name, such as “October”.
    var name: String { Wording.Dates.months[numberInYear - 1] }
    /// The name in three letters, such as “Oct”.
    var shortName: String { Wording.Dates.short(name) }
}

extension Weekday {
    /// The name, such as “Monday”.
    var name: String { Wording.Dates.weekdays[rawValue] }
    /// The first letter of the name, such as “M”.
    var letter: String { String(name.prefix(1)) }
    /// The name in three letters, such as “Mon”.
    var shortName: String { Wording.Dates.short(name) }
}
