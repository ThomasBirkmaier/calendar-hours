#if os(macOS)
    /// The sizes of the window on a Mac, in points and with its bar.
    enum WindowSize {
        /// When it opens for the first time.
        static let width = 1_120.0
        static let height = 720.0
        /// The smallest one, which has room for everything at the default text size.
        static let leastWidth = 400.0
        static let leastHeight = 600.0
    }
#endif
