extension Wording {
    /// The figures of a month and a year, and the days that are still needed on site.
    enum Periods {
        static let moreDays = Counted(one: "more day", many: "more days")
        /// The same below days on site, where little room is left.
        static let more = Counted(one: "more", many: "more")

        static func targetToday(_ hours: String) -> String { "Target today \(hours)" }
        static func spokenTargetToday(_ hours: String) -> String { "target up to today \(hours)" }

        static func spokenMoreDays(_ days: String) -> String { "\(days) on site needed" }
    }
}
