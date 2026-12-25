/// The numbers of the home screen that only its views need: lengths in points, times in seconds.
///
/// The heights, the columns and the sizes of the large figures come from the room.
enum HomeDesign {
    /// The sizes of the texts.
    enum Size {
        /// The names and figures of month and year.
        static let row = 20.0
        /// The name and the dates of the week, and the buttons.
        static let name = 17.0
        /// The other calendars, the split of the days, causes and notes.
        static let small = 15.0
        /// The notes below the bars.
        static let note = 13.0
    }

    /// The figures of the week.
    enum Week {
        /// Between the name and the dates.
        static let dates = 8.0
        /// The parts of the way to the days on site and to the open week in which the dates and
        /// the bar go, and the one in which the split comes.
        static let datesGo = 0.0...0.35
        static let barGoes = 0.0...0.4
        static let splitComes = 0.55...1.0
        /// Between the hours and what stands behind them: at rest, in the open week and as a small
        /// figure.
        static let target = 10.0
        static let targetInOpen = 8.0
        static let targetInLine = 5.0
        /// The smallest size of a target, for which the hours make room.
        static let leastTarget = 11.0
        /// What the dates can lose of their size so that they fit.
        static let leastDates = 0.7
        /// The large figures stand closer than the font has them, as a part of their size.
        static let tracking = -0.045
        /// How far a large figure goes over its edge, as a part of its size.
        static let hoursOver = 0.04
        static let rateOver = 0.03
        /// The size of a dash in place of the hours, as a part of theirs.
        static let dash = 0.66
        /// How thick the bar of the days on site is while they are open.
        static let openBar = 7.0
        /// How far “On site” goes to the left for the chevron behind it, and the middle of this
        /// chevron before the right edge and above the foot.
        static let titleMoves = 17.0
        static let titleChevron = 5.0
        /// The foot of the split below the middle of the bar.
        static let split = 28.0
    }

    /// The rows of month and year.
    enum Row {
        /// The parts of the space for the name and for the hours, which share it.
        static let name = 0.42
        static let hours = 0.57
        /// What a text can lose of its size so that it fits.
        static let least = 0.7
        /// How far the foot of the texts is below the middle of their row when they are alone.
        static let alone = 6.0
        /// How far the hours go down beside the open days on site, and their size there.
        static let below = 20.0
        static let small = 0.57...0.74
        /// The parts of the way on which they go down and get smaller, and on which the bar goes.
        static let goesDown = 0.0...0.42
        static let getsSmaller = 0.0...0.62
        static let barGoes = 0.0...0.3
        /// The part of the way on which the split comes.
        static let splitComes = 0.6...1.0
        /// The space between the split and the rate, and what the split can lose of its size.
        static let split = 10.0
        static let leastSplit = 0.67
        /// A window of this width shows the long form of the split.
        static let wide = 410.0
        /// The part of the way on which the remaining days go while the rows become narrow.
        static let remainingGo = 0.0...0.3
        /// The part on which the target of today goes, which is where the strip will be.
        static let todayGoes = 0.0...0.5
    }
}
