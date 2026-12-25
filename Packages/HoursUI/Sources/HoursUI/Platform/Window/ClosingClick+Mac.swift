#if os(macOS)
    /// The click that has hidden the rules.
    ///
    /// While they are on show, the system hides them as soon as the button of the mouse goes down.
    /// The end of the same click may not show them again.
    struct ClosingClick {
        private var number: Int?

        /// Notes the click that has hidden them.
        ///
        /// - Parameter click: Its number, or nil when it was no click.
        mutating func note(_ click: Int?) { number = click }

        /// Returns whether a click may show them.
        ///
        /// - Parameter click: Its number, or nil for a key.
        /// - Returns: Whether it is another one.
        func allows(_ click: Int?) -> Bool { click == nil || click != number }
    }
#endif
