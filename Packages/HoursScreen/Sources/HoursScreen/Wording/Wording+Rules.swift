extension Wording {
    /// How the hours are counted.
    enum Rules {
        static let work = "Work counts, breaks don’t."
        static let onSite = "On site: a day with a commute."
        static let atHome = "Home: any other work day."
        static let dayOff = "Days off lower the target: \(daysOff)."
        static let dayOffOnSite = "Days off lower the target and count as on site: \(daysOff)."
        static let today = "Where the target stands today."

        private static let daysOff = "vacation, sick days and non-working holidays"
    }
}
