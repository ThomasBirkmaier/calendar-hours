#if os(macOS)
    import HoursScreen

    /// What takes the keys in the content of the window.
    enum ContentStop: Hashable {
        /// The weeks.
        case strip
        /// The days of the opened week, which are one stop for the Tab key.
        case days
        /// A button, which is known by what it asks for, or by nil when it only turns a page.
        case button(Tap?)
    }
#endif
