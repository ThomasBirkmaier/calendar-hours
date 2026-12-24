extension Wording {
    /// The calendars whose hours stand beside the work.
    enum OtherCalendars {
        static let closeList = "Close the list"
        static let spokenNoHours = "no hours"
        static let spokenMore = Counted(one: "more calendar", many: "more calendars")

        static func more(_ number: String) -> String { "+\(number)" }
    }
}
