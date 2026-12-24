extension Wording {
    /// How the hours are counted.
    enum Rules {
        static let work = "Work counts, breaks don’t."
        static let onSite = "On site: a day with a commute."
        static let atHome = "Home: any other work day."
        static let dayOff =
            "Vacation, sick days and non-working holidays: less target, count as on site."
        static let today = "Where the target stands today."
    }
}
