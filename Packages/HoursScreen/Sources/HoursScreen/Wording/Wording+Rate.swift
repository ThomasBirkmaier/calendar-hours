extension Wording {
    /// The attendance rate.
    enum Rate {
        static let title = "On site"

        static func spoken(_ number: String) -> String { "\(number) percent on site" }
    }
}
