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

        /// The hours of the same period when this is a button on days on site, or nil.
        var hours: Self? {
            if case .button(let tap) = self { tap?.onHours.map { .button($0) } } else { nil }
        }
    }
#endif
