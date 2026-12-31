import HoursCore

extension Wording {
    /// The widgets and the age of their figures.
    enum Widgets {
        static let noAccess = "No access"
        static let workNotChosen = "Work calendar not chosen"
        static let noWorkCalendar = "No work calendar"
        static let outdated = "Open the app to refresh"
        static let outdatedShort = "Open app"
        /// Stands before the present week as long as another one is read, and always below its
        /// column.
        static let now = "Now"
        /// Stands behind the name of a month and above the attendance rates of a round widget.
        static let onSite = "on site"
        /// Stands there above hours.
        static let hours = "hours"

        /// Returns the name below the column of a week, such as “W41”.
        static func week(_ number: String) -> String { "\(letter(of: .week))\(number)" }

        /// Returns the letter of a period, which is all that a round widget has room for.
        static func letter(of unit: Period.Unit) -> String {
            switch unit {
            case .week: "W"
            case .month: "M"
            case .year: "Y"
            }
        }

        /// Returns the name of a period with its attendance rate, such as “October · 59% on site”.
        static func rate(_ rate: String, of period: String) -> String {
            "\(period) · \(rate) \(onSite)"
        }

        /// Returns target hours that stand by themselves, such as “Target 151.2”.
        static func target(_ hours: String) -> String { "Target \(hours)" }

        /// Tells the hours and why nothing stands behind them, such as “37.5 h, calendar missing”.
        static func hours(_ hours: String, beside cause: String) -> String {
            "\(hours), \(cause.lowercased())"
        }

        static func asOf(_ time: String) -> String { "As of \(time)" }
    }
}
