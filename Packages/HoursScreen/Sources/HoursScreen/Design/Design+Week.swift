extension Design {
    /// The line of the week above the strip: its days side by side, each as long as its hours.
    enum DayLine {
        /// The height of a day, and the same while the days on site are open.
        static let block = 22.0
        static let blockOfDays = 9.0
        /// The space between two days.
        static let gap = 2.5
        /// The least width of a day or an event, so that a short one stays seen.
        static let least = 2.0
        static let radius = 4.0
        static let radiusOfDays = 2.5
        /// The space beside the letter of a day at which it is gone on the way and at which it is
        /// whole, which it needs at rest.
        static let letterSides = 1.0...3

        /// How far the thin rest up to the target begins behind the hours, or behind nothing.
        static let railHead = 1.0...4
        /// The space from the hours to the target at which this rest is gone on the way and at
        /// which it is whole, which it needs at rest.
        static let railComes = 4.0...7
        /// The target of a week with fewer hours to work than this has no mark.
        static let leastTarget = 0.3
        /// The marks above and below the line at the target.
        static let notch = 5.0
        static let notchAir = 2.5
        /// The mark below today.
        static let today = 10.0
        static let todayAir = 6.0
        /// How far around the present week it is seen, in weeks.
        static let todayGoes = 0.0...0.45

        /// A day off, and the space between the last one and the end of the hours.
        static let dot = 3.5
        static let dotsFoot = 8.0
        /// The width that a long week leaves for each dot where the hours have the whole width.
        static let dotRoom = 14.0
        /// The hours for which a day off has room in a week without a target.
        static let day = 8.0

        /// From the line to the foot of what stands below it, and the space between two reasons.
        static let noteFoot = 34.0
        static let noteGap = 10.0
        /// The reason of so many days begins at the first dot instead of standing below its middle.
        static let manyDays = 3
    }

    /// The days of the opened week by their times.
    enum DayTime {
        /// From when to when the times go in a usual week, in hours.
        static let usual = 7.0...19
        /// The room for the name of a day on the left of the times, and for its hours on the right.
        static let head = 68.0
        static let foot = 58.0
        static let radius = 5.0
        /// The least width of an hour in a usual week.
        static let leastHour = 8.0
        /// The space beside the title of an event at which it is gone on the way and at which it is
        /// whole, which it needs at rest.
        static let titleSides = 1.0...3
        /// A day whose titles stand for less than one of so many of its hours has none, and so has
        /// a whole week.
        static let titlesOfDay = 3.0
        static let titlesOfWeek = 2.0
        /// How long the last word of a short title is at least.
        ///
        /// A title such as “The” or “1:1” would say nothing.
        static let shortestWord = 4
        /// The space between two events up to which their corners get round and their walls full.
        static let rounds = 0.0...5
        static let closes = 0.0...2
        /// From the last event of a day off to its dot, and from the start of the times to the dot
        /// of a day without events.
        static let dotAir = 10.0
        static let dotHead = 5.0
        /// From the middle of the dot to the name of the reason.
        static let nameHead = 12.0
        /// What stays free of lines around this name.
        static let nameAir = 3.0
        /// The end of the date, from the left margin.
        static let date = 56.0
    }

    /// The scale above the days of the opened week.
    enum DayScale {
        /// From the foot of the times to the first day.
        static let foot = 13.0
        static let tick = 3.0
        static let line = 0.8
        /// The hours between two times, of which the first one is taken that leaves this space.
        static let step = 4
        static let wideStep = 6
        static let widestStep = 12
        static let air = 12.0
        /// How far a time is seen when it comes in from the end of the scale.
        static let edge = 1.0...8
    }

    /// The line at the time that it is, in the row of today.
    enum NowInRow {
        /// The space on each side of it in a block and in a commute.
        static let air = 1.333
        /// How far beside a text it leaves out the height of this text, and from where on it has
        /// its whole length again.
        static let textSides = 2.0...4
    }

    /// What goes and what comes on the way from one week to another and while the week opens, in
    /// parts of the way.
    enum WeekChange {
        /// What only one of two weeks has is gone before what only the other one has comes.
        static let lastGoes = 0.0...0.45
        static let nextComes = 0.55...1
        /// A day whose letter or title stands on black in one week and on white in the other one
        /// has none in between.
        static let text = 0.6...0.95
        /// How far something that only one of two weeks has must be there until it is whole, while
        /// it goes to its place: a day in the line, the target or the rest up to it.
        static let comes = 0.0...0.5
        /// Up to here hours that go to those of another reading are as good as at rest, and from
        /// here on they are so again, as are hours that fill the line at the start.
        static let setsOut = 0.0...0.1
        static let settled = 0.9...1
        /// How soon nothing shines through a block that comes.
        static let covers = 0.0...0.25

        /// The rest of the line and what stands below it.
        static let lineGoes = 0.0...0.16
        /// The reasons for days off, before the first day passes them.
        static let reasonsGo = 0.0...0.06
        /// The rest of the line when the days on site open and when the settings do.
        static let lineGoesForDays = 0.0...0.3
        static let goesForSettings = 0.0...0.14
        /// The blocks grow to the height that they have in their rows.
        static let blockGrows = 0.0...0.5
        static let scaleComes = 0.6...1
        static let timesCome = 0.82...1
    }

    /// What comes and goes while a day spreads into its row, in parts of this way.
    enum Spread {
        /// The letter of a day of one event.
        ///
        /// That of several is gone before a break opens in the middle.
        static let letterGoes = 0.0...0.25
        /// Where an event that is half there, because only one of two weeks has it, is half seen.
        ///
        /// Before, more of it is told by its width.
        static let eventComes = 0.1
        static let titleComes = 0.5...0.8
        static let commuteComes = 0.7...1
        /// The name of a day comes at the latest on the last tenth.
        static let nameComes = 0.0...0.9
    }

    /// The hairline around the figure that is open above the strip.
    enum OpenFigure {
        /// The part of the way of the week on which its frame comes.
        static let comes = 0.3...0.9
        /// The part on which that of the days on site goes, before a day leaves the line.
        static let daysReturn = 0.0...0.12
        /// The space on the left and on the right of it.
        static let side = 8.0
        /// From its upper edge to the foot of the headline, and from the foot of the figures to
        /// its lower edge.
        static let head = 21.0
        static let foot = 13.0
        static let radius = 12.0
    }
}
