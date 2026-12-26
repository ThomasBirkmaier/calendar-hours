/// The numbers of the buttons and the panel of glass: lengths in points, times in seconds.
enum GlassDesign {
    /// The “i”, from the middle of its button.
    enum Info {
        /// The ends of the stem: above and below the middle.
        static let head = 1.3
        static let foot = 6.0
        /// The middle of the dot above the middle of the button, and its radius.
        static let dot = 5.6
        static let radius = 1.4
    }

    /// The two lines with their rings, in a square.
    enum Sliders {
        static let side = 25.0
        static let line = 1.6
        static let start = 3.5
        static let end = 21.5
        static let upper = 8.5
        static let lower = 16.5
        static let rightRing = 16.0
        static let leftRing = 9.0
        static let radius = 2.6
    }

    /// The way back to today.
    enum Today {
        static let width = 112.0
        /// The chevron, which points to one side, and its middle beside the word.
        static let chevronWidth = 4.0
        static let chevronHeight = 8.0
        static let chevron = 13.5
        /// Its size and how much lower it is when it begins to come.
        static let small = 0.82
        static let lower = 8.0
    }

    /// What has to be said in the place of the way back to today.
    enum Notes {
        /// From line to line, and closer from this number of notices on.
        static let line = 17.0
        static let closeLine = 16.0
        static let many = 3
        /// The least height of what a finger can touch.
        static let box = 44.0
    }

    /// The panel of rules.
    enum Panel {
        /// From the edges of the window, and above the buttons.
        static let side = 12.0
        static let foot = 10.0
        static let widest = 372.0
        static let corner = 28.0
        /// What stays free around the texts.
        static let air = 9.0
        static let left = 14.0
        static let right = 24.0
        /// The least height of a rule, and the space behind its sign.
        static let row = 40.0
        static let sign = 12.0
        /// From one line of a rule to the next one.
        static let line = 18.75
        /// The least that stays free between two rules or their signs.
        ///
        /// In rows of the least height one with two lines and its neighbour have hardly more.
        static let gap = 11.0
        /// How long the glass takes to come out of its button, how much it swings at the end, and
        /// how long it takes to go back.
        static let opens = 0.45
        static let swing = 0.15
        static let closes = 0.3
        /// When the texts come, how long they take, and how much lower they begin.
        static let delay = 0.17
        static let comes = 0.2
        static let lower = 10.0
        /// How long the texts take to go.
        static let goes = 0.05
    }

    /// The height of a button and the width of a round one.
    static let button = 48.0
    /// The width of the button that closes the settings.
    static let done = 84.0
    /// From the edges of the window and from the foot of the safe area to the buttons.
    static let side = 16.0
    static let foot = 9.0
    /// The line of the “i” and of chevrons on a button.
    static let line = 1.9
    /// How long “Today” and the words on a button take to come.
    static let fade = 0.25
    /// How long a button takes to become wider.
    static let widening = 0.45
}
