extension Design {
    /// The row for a cause.
    enum Note {
        static let height = 44.0
        /// From the line of the week to the row.
        static let head = 8.0
        /// From the cause to the frame of the word that leads to what is missing.
        static let gap = 14.0
        /// How much wider and higher than its frame the box of this word is, at each side.
        static let wider = 4.0
        static let higher = 10.0
    }

    /// A word with a line around it, which opens a question.
    enum Word {
        /// From the line of text to its frame.
        static let side = 9.0
        static let head = 3.0
        static let foot = 4.0
    }
}
