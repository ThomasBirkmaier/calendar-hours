extension Design {
    /// What a pointer reads on the strip.
    enum Pointer {
        /// How long all of it takes to come and to go.
        static let fades = 0.24

        /// From the top of the strip to its label, how high this is, and how round.
        static let head = 5.0
        static let height = 18.0
        static let radius = 4.0
        /// The space beside its words, between two of them, and before what belongs to a figure.
        static let side = 6.0
        static let between = 10.0
        static let behindFigure = 4.0
        /// How far it stays away from the glass and from the edges of the window.
        static let besideGlass = 6.0
        static let besideWindow = 8.0
        /// So many weeks behind the cursor it goes from one side of the glass to the other.
        static let turn = 0.25
    }
}
