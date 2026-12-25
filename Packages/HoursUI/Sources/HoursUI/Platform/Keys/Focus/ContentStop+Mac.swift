#if os(macOS)
    /// What takes the keys in the content of the window, besides the buttons.
    enum ContentStop {
        /// The weeks.
        case strip
        /// The days of the opened week, which are one stop for the Tab key.
        case days
    }
#endif
