#if os(macOS)
    import HoursCore

    /// The words in the menus, which `Wording` does not have, because only a Mac has menus.
    enum MenuWords {
        static let close = "Close"
        static let daysOnSite = "Days on Site"
        static let others = "Other Calendars"
        static let rules = "How It Counts"
        static let settings = "Settings…"
        static let undo = "Undo"
        static let redo = "Redo"

        /// Returns the name of a length of time.
        static func name(of unit: Period.Unit) -> String {
            switch unit {
            case .week: "Week"
            case .month: "Month"
            case .year: "Year"
            }
        }
    }
#endif
