extension Design {
    /// The texts of the week above the strip in the default size.
    enum Text {
        static let small = 13.0
        private static let usual = 15.0
        private static let large = 17.0

        /// The letter of a day in the line.
        static let letter = TextStyle(size: small, weight: .semibold)
        static let title = TextStyle(size: small, weight: .medium)
        static let time = TextStyle(size: small, weight: .regular)
        /// Reasons for days off, and what stands for a day or a week without an event.
        static let note = TextStyle(size: usual, weight: .regular)
        /// The framed word beside a cause.
        static let word = TextStyle(size: usual, weight: .semibold)
        static let weekday = TextStyle(size: usual, weight: .medium)
        static let date = TextStyle(size: usual, weight: .regular)
        static let hours = TextStyle(size: large, weight: .semibold)
        /// The weekday and the date of today.
        static let today = TextStyle(size: usual, weight: .bold)
        static let dateOfToday = TextStyle(size: usual, weight: .semibold)

        /// From the middle of a line of text to its foot, as a part of its size.
        static let foot = 0.355
        /// The height of a line of text, as a part of its size.
        static let line = 1.2
    }
}
