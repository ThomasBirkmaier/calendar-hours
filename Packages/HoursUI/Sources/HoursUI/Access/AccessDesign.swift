/// The numbers of the page without calendar access: lengths in points, times in seconds.
enum AccessDesign {
    /// The outlines of five days, and the scale below them.
    enum Week {
        /// The widths of the wide, the ordinary and the short days.
        static let wide = 50.0
        static let ordinary = 42.0
        static let short = 38.0
        static let shortest = 34.0
        static let height = 20.0
        static let corner = 5.0
        static let gap = 4.0
        /// Between the days and the scale.
        static let foot = 6.5
        /// From one tick of the scale to the next, and how long a tick is.
        static let step = 8.0
        static let tick = 3.0
    }

    /// The title.
    enum Title {
        static let size = 34.0
        /// The height of a line as a part of the size.
        static let line = 1.15
        static let tracking = -0.025
        /// Between the scale and the first line.
        static let head = 16.0
    }

    /// Why the app needs the access.
    enum Detail {
        static let size = 17.0
        static let line = 1.4
        static let widest = 330.0
        /// Between the title and this text.
        static let head = 8.0
    }

    /// The button that leads to the access.
    enum Button {
        /// Between the last line and the button.
        static let head = 26.0
        static let height = 50.0
        static let side = 24.0
        /// Between the button and the words below it.
        static let foot = 12.0
        /// The least room above and below large words.
        static let air = 14.0
        /// How much is seen of it while a finger presses it.
        static let pressed = 0.85
    }

    /// From the edge of the window to the texts.
    static let left = 20.0
    /// The part of the width that stays free at the foot of the window.
    static let free = 0.08
    /// How long the page takes to come.
    static let comes = 0.3
}
