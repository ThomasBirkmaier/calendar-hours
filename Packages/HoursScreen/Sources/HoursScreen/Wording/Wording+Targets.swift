extension Wording {
    /// The weekly targets with their first months, and the goal on site.
    enum Targets {
        static let setTarget = "Set a weekly target"
        static let addChange = "Add a change"
        static let undo = "Undo"
        static let earlier = "One month earlier"
        static let later = "One month later"
        static let less = "Less"
        static let more = "More"
        static let daysOnSite = "Days on site"
        static let goal = "Goal on site"

        /// Returns hours with a narrow space that keeps their unit beside them.
        static func hours(_ number: String) -> String { "\(number)\u{202F}\(Hours.unit)" }
        static func month(_ name: String, _ year: String) -> String { "\(name) \(year)" }
        static func remove(_ month: String) -> String { "Remove the target from \(month)" }
        static func spokenTarget(_ hours: String, _ month: String) -> String {
            "\(hours) a week from \(month)"
        }
        static func spokenGoal(_ percent: String) -> String { "\(percent) percent a month" }
    }
}
