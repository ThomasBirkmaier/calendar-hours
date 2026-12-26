extension Design {
    /// The widths of a window from which on it has an arrangement.
    enum Arrangement {
        static let page = 680.0
        static let sheet = 1_040.0
        /// How much narrower than that it can get before it loses this arrangement again.
        static let stays = 16.0
    }
}
