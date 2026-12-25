extension Design {
    /// The glass over the week that is read.
    enum Runner {
        /// From the upper edge of the strip to its own.
        static let top = 4.5
        /// What it covers on each side of the week in a month, and of a single week on a small and
        /// on a large screen, where it stays clear of the longest dates beside it.
        static let besideMonth = 1.5
        static let besideWeek = 2.0...4
        /// The same beside a week, a month and a year in a wide window.
        static let besideWhenWide = 4.0
        /// Half of its width in a year, in weeks.
        static let weeksInYear = 1.75
        /// The least space between it and the edge of the screen.
        static let margin = 2.0
        /// How far it reaches below the line of the columns, without and with a figure in it.
        static let foot = 5.0...26
        static let radius = 8.0...16
        /// The same in a wide window, in a year and otherwise.
        static let radiusWhenWide = 9.0...14
        /// How much the glass of the system grows under a finger at its top and at its foot.
        static let swell = 7.0
        /// How much it grows on each side: always, and for each point of its width.
        ///
        /// Read from pictures of a week, a month and a year, exact to a tenth of a point.
        static let swellOfSide = (least: 0.4, part: 0.022)

        /// The width of the rims at both sides, which bend what lies below them: in a month, for a
        /// single week and in a year.
        static let rim = 7.0...9.5
        static let rimInYear = 5.0
        /// How much wider a rim gets under a finger.
        static let swellOfRim = 1.8
    }

    /// How the rims of the glass bend what lies below them.
    enum Bend {
        /// From how far inside a rim the light comes at the very edge, as a part of its width.
        ///
        /// From one half on, the picture would fold over and show a line twice.
        static let across = 0.48
        /// The part of this that is left on the days on site, whose dates have to be read.
        static let acrossOfDays = 0.5
        /// How much of its height over the line of the columns a thing gains at the very edge, for
        /// each point of the width of the rim.
        static let raised = 0.0032
        /// The longest straight piece in a rim, and in a round corner.
        static let piece = 1.5
        static let pieceOfCorner = 1.0
        /// Even the smallest corner has so many pieces.
        static let leastPieces = 3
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
