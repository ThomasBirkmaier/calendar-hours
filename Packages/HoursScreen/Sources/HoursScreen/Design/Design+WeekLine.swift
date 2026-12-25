extension Design {
    /// The line of the week in the widgets.
    enum WeekLine {
        /// How many hours the line has room for at least.
        ///
        /// So an ordinary week does not fill it, and the days of two such weeks are drawn to the
        /// same scale. Without days on site the weekly target has a say in this, if there is one.
        static let leastHours = 44
    }
}
