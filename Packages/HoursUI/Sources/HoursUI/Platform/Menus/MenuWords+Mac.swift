#if os(macOS)
    import HoursCore

    /// The words in the menus, which `Wording` does not have, because only a Mac has menus.
    enum MenuWords {
        static let close = "Close"
        static let daysOnSite = "Days on Site"
        static let others = "Other Calendars"
        static let today = "Go to Today"
        static let rules = "How It Counts"

        /// Returns the name of a length of time.
        static func name(of unit: Period.Unit) -> String {
            switch unit {
            case .week: "Week"
            case .month: "Month"
            case .year: "Year"
            }
        }

        /// Returns the name of the way back by one of these lengths.
        static func previous(_ unit: Period.Unit) -> String { "Previous \(name(of: unit))" }

        /// Returns the name of the way on by one of these lengths.
        static func next(_ unit: Period.Unit) -> String { "Next \(name(of: unit))" }
    }
#endif
