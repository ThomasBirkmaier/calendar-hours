import HoursCore

extension Wording {
    /// What the figures are made of: days, their events and the parts of a longer period.
    enum Days {
        static let counted = Counted(one: "day", many: "days")
        /// Stands for “On site” in a narrow row.
        static let shortOnSite = "Site"
        static let commute = "Commute"
        static let noWork = "No work"
        static let noWorkAndNoCommute = "No work, no commute"
        static let noEvents = "No events"
        static let noDaysYet = "No days yet"
        static let noRecordedDays = "No recorded days"

        /// Returns how many days there are of a kind, such as “2 home”.
        static func count(_ number: String, _ kind: String) -> String {
            "\(number) \(kind.lowercased())"
        }

        /// Returns some of all days, such as “13 of 22 days”.
        static func part(_ number: String, of days: String) -> String { "\(number) of \(days)" }

        /// Returns a time on another day than the one that is on show, such as “Mon 22:00”.
        static func time(_ time: String, on day: String) -> String { "\(day) \(time)" }
        static func spokenHours(_ hours: String, on day: String, isOnSite: Bool) -> String {
            "\(day) \(hours)" + (isOnSite ? " on site" : "")
        }
        static func spokenEvent(_ title: String, _ start: String, _ end: String) -> String {
            "\(title) from \(start) to \(end)"
        }
        static func spokenCommute(_ event: String) -> String { "\(event) as a commute" }
    }
}

extension DayKind {
    /// The name, such as “Not recorded”.
    var name: String {
        switch self {
        case .recorded(let attendance): attendance.name
        case .open: "Nothing planned"
        case .notRecorded: "Not recorded"
        }
    }
}

extension DayRecord.Attendance {
    /// All kinds in the order in which they are named.
    static let inOrder = [onSite, atHome, dayOff]

    /// The name, such as “On site”.
    var name: String {
        switch self {
        case .onSite: Wording.Rate.title
        case .atHome: "Home"
        case .dayOff: "Off"
        }
    }
}

extension DayOff.Reason {
    /// The name, such as “Holiday”.
    var name: String {
        switch self {
        case .holiday: "Holiday"
        case .sickness: "Sick"
        case .vacation: "Vacation"
        }
    }
}
