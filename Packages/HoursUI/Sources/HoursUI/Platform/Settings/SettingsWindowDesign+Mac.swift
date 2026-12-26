#if os(macOS)
    /// The sizes of the window of the settings, in points.
    enum SettingsWindowDesign {
        /// The button of the first start.
        enum Start {
            static let height = 32.0
            static let size = 14.0
            static let air = 6.0
            /// What stays free between the sentences and the button.
            static let head = 12.0
        }

        /// How far the window lies from the main window, or without room beside that one, from the
        /// edge of the display and from the times above the days, which it leaves uncovered.
        enum Place {
            static let beside = 16.0
            static let edge = 10.0
            static let belowTimes = 8.0
        }

        static let width = 440.0
        /// What stays free on each side of the sentences, above them and below them.
        static let side = 26.0
        static let head = 8.0
        static let foot = 20.0
        /// The height of a sentence.
        static let line = 40.0
        /// The most height of the text, and the part of the display that it may take.
        static let highest = 640.0
        static let partOfDisplay = 0.72
        /// The height before there is anything to say.
        static let empty = 300.0
    }
#endif
