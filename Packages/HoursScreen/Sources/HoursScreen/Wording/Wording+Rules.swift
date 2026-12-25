extension Wording {
    /// How the hours are counted.
    enum Rules {
        static let work = "Work counts, breaks don’t."
        static let onSite = "On site: a day with a commute."
        static let atHome = "Home: any other work day."
        static let dayOff = "\(daysOff): less target."
        static let dayOffOnSite = "\(daysOff): less target, count as on site."
        static let target = "A line above a week: below target."
        static let today = "Where the target stands today."

        private static let daysOff = "Vacation, sick days and holidays off"
    }
}
