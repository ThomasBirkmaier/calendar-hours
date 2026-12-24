import HoursCore

extension Wording {
    /// The reasons why days are off.
    enum DaysOff {
        static func spoken(_ kind: String, _ title: String) -> String { "\(kind), \(title)" }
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
