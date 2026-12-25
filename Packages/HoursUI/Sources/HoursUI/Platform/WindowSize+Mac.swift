#if os(macOS)
    /// The sizes of the window on a Mac, in points.
    enum WindowSize {
        /// The picture when the window opens for the first time.
        static let width = 440.0
        static let height = 840.0
        /// The smallest picture, which has room for everything at the default text size.
        static let leastWidth = 390.0
        static let leastHeight = 620.0
        /// The bar with the buttons of the window, which lies above the picture.
        static let bar = 32.0
    }
#endif
