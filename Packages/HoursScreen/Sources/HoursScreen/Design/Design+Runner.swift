extension Design {
    /// The glass over the week that is read.
    enum Runner {
        /// From the upper edge of the strip to its own.
        static let top = 4.5
        /// What it covers beside the week, on each side: in a month and for a single week.
        static let sides = 1.5...4
        /// Half of its width in a year, in weeks.
        static let weeksInYear = 1.75
        /// The least space between it and the edge of the screen.
        static let margin = 2.0
        /// How far it reaches below the line of the columns, without and with a figure in it.
        static let foot = 5.0...26
        static let radius = 8.0...16
        /// How much the glass of the system grows under a finger: on each side, and at its top and
        /// at its foot.
        static let swell = (side: 3.0, end: 7.0)

        /// The width of the rims at both sides, which bend what lies below them: in a month, for a
        /// single week and in a year.
        static let rim = 7.0...9.5
        static let rimInYear = 5.0
        /// How much wider a rim gets under a finger, as a part of what the glass grows on a side.
        static let swellOfRim = 0.6
        /// The part of a rim in which no text stands, because text is never bent.
        static let clear = 0.6
    }

    /// The hairline in the glass, with a head at the top of the strip and a ring on the target.
    enum Cursor {
        static let ring = 4.0
        static let head = (width: 9.0, height: 5.5)
        /// What stays free of the weeks in the glass: the width along the hairline and the radius
        /// around the ring.
        static let air = 4.0
        static let ringAir = 6.2
        /// Where the hairline ends below the top of the strip when the week has no target, and when
        /// dates stand below it.
        static let end = 14.0
        static let endOfDays = 5.0
        /// The part of the way from one week to the next on which the ring goes to its target.
        static let steps = 0.35...0.65
        /// The end below the line of the columns, which shows the week in a year.
        static let tick = 3.0
        /// How high the ring stands when it is clear of this end.
        static let clear = 4.0...6
    }
}
