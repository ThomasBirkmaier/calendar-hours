extension Wording {
    /// The words behind a number, such as “hour” and “hours”.
    struct Counted {
        /// The words behind a single one.
        let one: String
        /// The words behind every other number, also behind a part of one.
        let many: String

        /// Returns a number with the words that belong to it, such as “3 more days”.
        func text(_ number: String, isOne: Bool) -> String {
            "\(number) \(isOne ? one : many)"
        }
    }
}
