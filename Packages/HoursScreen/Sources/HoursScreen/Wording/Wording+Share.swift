extension Wording {
    /// The share of the days on site.
    enum Share {
        static let title = "On site"
        static let spokenNothing = "no recorded days"

        /// Returns a share with a narrow space that keeps its sign beside the number.
        static func percent(_ number: String) -> String { "\(number)\u{202F}%" }
        static func spoken(_ number: String) -> String { "\(number) percent on site" }
    }
}
