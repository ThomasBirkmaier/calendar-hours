extension Wording {
    /// The calendars whose hours stand beside the work.
    enum OtherCalendars {
        static let closeList = "Close the list"
        static let spokenNoHours = "no hours"
        static let spokenMore = Counted(one: "more calendar", many: "more calendars")

        /// Returns the hours of a calendar with its name, such as “Training 3.5”.
        static func hours(_ hours: String, of calendar: String) -> String { "\(calendar) \(hours)" }
    }
}
