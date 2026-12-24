extension Wording {
    /// The calendars whose hours stand beside the work.
    enum OtherCalendars {
        static let closeList = "Close the list"
        static let spokenNoHours = "no hours"

        static func more(_ number: String) -> String { "+\(number)" }
        static func spokenOneMore(_ number: String) -> String { "\(number) more calendar" }
        static func spokenMore(_ number: String) -> String { "\(number) more calendars" }
        static func spoken(_ calendar: String, in period: String) -> String {
            "\(calendar), \(period)"
        }
    }
}
