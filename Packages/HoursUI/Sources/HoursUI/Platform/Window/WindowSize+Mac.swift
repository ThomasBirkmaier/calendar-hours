#if os(macOS)
    /// The sizes of the window on a Mac, in points.
    enum WindowSize {
        /// When it opens for the first time, with its bar.
        static let width = 1_120.0
        static let height = 720.0
        /// The smallest content below the bar in which the weeks have room.
        ///
        /// In a lower one the list for large text would take their place, and no key would reach
        /// anything.
        static let leastWidth = 400.0
        static let leastHeight = 548.0
    }
#endif
