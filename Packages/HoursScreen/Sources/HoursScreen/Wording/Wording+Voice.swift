import HoursCore

extension Wording {
    /// What VoiceOver alone says, and what stands in a menu.
    enum Voice {
        static let open = "Open"
        static let closed = "Closed"

        /// Returns what the strip goes on by.
        static func strip(_ unit: Period.Unit) -> String {
            switch unit {
            case .week: "Week"
            case .month: "Month"
            case .year: "Year"
            }
        }
        static func next(_ unit: String) -> String { "Next \(unit)" }
        static func previous(_ unit: String) -> String { "Previous \(unit)" }
        static func sentences(_ sentences: [String]) -> String {
            sentences.joined(separator: ". ")
        }
    }
}
