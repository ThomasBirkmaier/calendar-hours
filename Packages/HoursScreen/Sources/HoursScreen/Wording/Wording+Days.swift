import HoursCore

extension Wording {
    /// What the figures are made of: days, their events and the parts of a longer period.
    enum Days {
        static let home = "Home"
        static let off = "Off"
        /// A weekday from today on that nothing is planned for.
        static let open = "Open"
        /// A weekday that has passed.
        static let notRecorded = "Not recorded"
        static let commute = "Commute"
        /// Stands where a day or a month has no hours.
        static let noHours = "–"
        static let noWork = "No work, no commute"
        /// Stands for an event that the calendar holds without a title.
        static let noTitle = "No title"

        static func date(_ weekday: String, _ date: String) -> String { "\(weekday) \(date)" }
        static func spokenDate(_ weekday: String, _ date: String) -> String {
            "\(weekday), \(date)"
        }
        /// Returns a time on another day than the one that is on show, such as “Mon 22:00”.
        static func time(_ time: String, on day: String) -> String { "\(day) \(time)" }
        static func spokenEvent(_ title: String, _ start: String, _ end: String) -> String {
            "\(title) from \(start) to \(end)"
        }
        static func spokenCommute(_ event: String) -> String { "\(event) as a commute" }
    }
}

extension Weekday {
    /// The name in three letters, such as “Mon”.
    var shortName: String { Wording.Dates.short(name) }
}

extension WeekColumn.Kind {
    /// The name, such as “On site”.
    var name: String {
        switch self {
        case .onSite: Wording.Share.title
        case .home: Wording.Days.home
        case .off: Wording.Days.off
        case .open: Wording.Days.open
        case .notRecorded: Wording.Days.notRecorded
        }
    }
}
