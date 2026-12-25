extension Wording {
    /// The weekly targets with their first months, and the goal on site.
    enum Targets {
        static let setTarget = "Set a weekly target"
        static let addChange = "Add a change"
        static let undo = "Undo"
        /// Stands for the month of the earliest target.
        static let first = "At first"
        /// Takes the target away when there is no other one.
        static let removeOnly = "Remove the weekly target"
        static let earlier = "One month earlier"
        static let later = "One month later"
        static let less = "Less"
        static let more = "More"
        static let daysOnSite = "Days on site"
        static let goal = "Goal on site"

        /// Returns hours with a narrow space that keeps their unit beside them.
        static func hours(_ number: String) -> String { "\(number)\u{202F}\(Hours.unit)" }
        static func remove(_ month: String) -> String { "Remove the target from \(month)" }
        static func spokenTarget(_ hours: String, _ month: String) -> String {
            "\(hours) a week from \(month)"
        }
        static func spokenFirst(_ hours: String) -> String { "\(hours) a week at first" }
        static func spokenGoal(_ percent: String) -> String { "\(percent) percent a month" }
    }
}
