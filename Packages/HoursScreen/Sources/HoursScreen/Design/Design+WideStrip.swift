extension Design {
    /// A year on the strip of a wide window, whose weeks have more room than on a phone.
    enum WideYear {
        /// The widths of a week between which its days take the place of one bar.
        ///
        /// They lie close together, so while an edge of the window moves both are hardly ever seen.
        static let keepsDays = 14.8...15
        /// The part of the way into a year on which the dates in the grid of days go.
        static let datesGo = 0.0...0.5

        /// How far the week beside the one at the cursor moves away from it, and the widths of a
        /// week through which this gets less.
        static let aside = 3.6...4.5
        static let asideShrinks = 14.0...28
        /// So many weeks on each side move, each one less than the one before it.
        static let weeksAside = 8.0
    }
}
