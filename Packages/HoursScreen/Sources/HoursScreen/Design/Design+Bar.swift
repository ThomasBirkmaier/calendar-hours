extension Design {
    /// The buttons of glass at the foot of the screen.
    enum Bar {
        /// From the round buttons to the edges of the window, and from all buttons to the foot of
        /// the safe area.
        static let side = 16.0
        static let foot = 9.0
        /// The height of all buttons, which is the width of the round ones as well.
        static let button = 48.0
        /// The width of the button that closes the settings.
        static let done = 84.0
        /// The least space between a button and a text beside it.
        static let gap = 12.0
    }
}
