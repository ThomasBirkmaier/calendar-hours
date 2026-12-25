extension Design {
    /// What stands on the line of the times while an event is read, where the days always stand.
    enum Reading {
        /// Its begin and its end, and its name.
        static let time = TextStyle(size: Text.small, weight: .semibold)
        static let name = TextStyle(size: Text.small, weight: .medium)
        /// The least space between two of these texts.
        static let gap = 12.0
        /// How near a text of the scale can come to them before it goes.
        static let near = 8.0
        /// From the foot of the times down to the two lines that lead to the event.
        static let head = 5.0
        /// The space between these lines and the line of a way to work.
        static let commuteAir = 1.0
        /// How far beside an event a pointer still lies on it.
        static let reach = 3.0
    }
}
