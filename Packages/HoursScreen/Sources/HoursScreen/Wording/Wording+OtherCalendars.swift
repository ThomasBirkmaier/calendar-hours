extension Wording {
    /// The calendars whose hours stand beside the work.
    enum OtherCalendars {
        static let closeList = "Close the list"
        static let closeTitles = "Close the titles"
        static let spokenNoHours = "no hours"
        /// What the number of the others leads to where the next ones take the place of these.
        static let nextPage = "More calendars"
        static let spokenMore = Counted(one: "more calendar", many: "more calendars")

        /// Returns the hours of a calendar with its name, such as “Training 3.5”.
        static func hours(_ hours: String, of calendar: String) -> String { "\(calendar) \(hours)" }
    }
}
