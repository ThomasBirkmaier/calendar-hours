import HoursScreen

/// The numbers of the choices in the settings: lengths in points, times in seconds.
enum ChoiceDesign {
    /// The dot in the colour of a calendar.
    enum Dot {
        static let size = 8.8
        /// What stays free on its left and on its right.
        static let left = 1.0
        static let right = 11.0
    }

    /// The hours of an average week as seven bars.
    enum Week {
        static let height = CalendarChoice.heightOfWeek
        static let bar = 7.0
        static let gap = 2.0
        static let least = 4.0
        static let corner = 1.6
        /// The radius of the dot for a day without hours.
        static let dot = 1.0
        /// Between the bars and the words behind them.
        static let right = 12.0
        static let days = 7
    }

    /// The tick, drawn in a square.
    enum Tick {
        static let size = 20.0
        static let line = 1.8
        static let left = 12.0
        /// How long it takes to be drawn.
        static let drawn = 0.28
    }

    /// The box of a holiday.
    enum Box {
        static let size = 22.0
        static let corner = 6.0
        static let right = 9.0
        /// The square of the tick in it, and its line.
        static let tick = 15.0
        static let line = 2.3
    }

    /// The name of a choice.
    enum Name {
        /// How far its foot lies below the middle of the row, alone and with a note.
        static let alone = 5.0
        static let above = -2.0
        /// From a foot to that of the note below it, to that of the larger words that speak for the
        /// choice, and from one line to the next one.
        static let note = 16.0
        static let evidence = 20.0
        static let line = 20.0
        /// How long a mark takes to go, and the name to take its place.
        static let goes = 0.12
        static let moves = 0.28
        /// The least room beside what speaks for the choice.
        static let least = 120.0
    }

    /// How many columns of holidays there are, and what stays free between them.
    static let pair = 2
    static let columns = 18.0
    /// Between a name and what stands behind it.
    static let gap = 8.0
}
