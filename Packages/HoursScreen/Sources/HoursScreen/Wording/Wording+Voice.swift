import HoursCore

extension Wording {
    /// What VoiceOver alone says.
    enum Voice {
        /// Returns what the strip goes on by.
        static func strip(_ unit: Period.Unit) -> String {
            switch unit {
            case .week: "Week"
            case .month: "Month"
            case .year: "Year"
            }
        }
        static func sentences(_ sentences: [String]) -> String {
            sentences.joined(separator: ". ")
        }
    }
}
