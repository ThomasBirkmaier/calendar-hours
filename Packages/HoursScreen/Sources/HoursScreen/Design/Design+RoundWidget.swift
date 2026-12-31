extension Design {
    /// The round widgets with several periods.
    enum RoundWidget {
        /// From how many hours on they have no decimal place, because it has no room there.
        ///
        /// Below them it has some, and a whole number would call 25 minutes of work none.
        static let leastWholeHours = 10
    }
}
