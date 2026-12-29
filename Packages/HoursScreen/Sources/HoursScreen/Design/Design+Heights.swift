extension Design {
    /// The heights of what stands above one another, and the sizes of its texts.
    ///
    /// They grow with the size of the text. Those that depend on what the column stands in are the
    /// numbers of a `Canvas`.
    enum Rest {
        static let figure = 82.0...112
        /// The height of a digit, as a part of the size of the text.
        static let digit = 0.727
        /// From the foot of the figure to the line of the week.
        static let lineHead = 29.0
        /// From the line of the week to the row of the month.
        static let monthHead = 45.0
        /// From the middle of the row of the month or the year to the foot of its text.
        static let rowText = -11.5
        /// The size of its text.
        static let rowSize = 20.0
        /// The sizes of the text of the target and of the days on site.
        static let target = 28.0
        static let share = 26.0
        /// The dates and months below the strip.
        static let foot = 46.0
    }

    /// The heights while the week is open.
    enum Open {
        static let figure = 44.0
        /// From the last day to the row of the month.
        static let daysFoot = 5.0
        /// The rows of the month and of the year.
        static let row = 46.0...60
        static let rowText = -0.5
        static let target = 21.0
        static let strip = 78.0...110
        /// The height of a day in a week of five; more days share the height of these.
        static let day = 44.0...54
        static let leastDay = 28.0
        static let block = 26.0
        /// The space above and below a block in its row, together.
        static let blockSides = 14.0
        /// With more space left over than this, the open week goes down with the row of the month,
        /// which would otherwise lie so low at rest that it had to go up when the week opens.
        static let mostAir = 350.0
        static let workingDays = 5
        static let days = 7
        /// The line of the time with the commute at the foot of opened hours, also below those of a
        /// month or a year.
        ///
        /// With days on site the frame, the times of day and the first day lie so much lower, and
        /// the strip gives as much.
        static let withCommute = 16.0
        /// From the foot of the figure of the week to that of this line, and in a sheet to it from
        /// the bars of the month and of the year.
        static let commuteFoot = 20.0
        /// The part of the way into these hours on which it comes, like the difference of the week.
        static let commuteComes = 0.6...1
        /// The space between this line and the lower edge of its row in which it comes, because the
        /// edge moves while hours open and while they give way to something else.
        static let commuteAir = 0.0...5
        /// How much of a calendar is on the strip of a page or a sheet while hours have less of
        /// this line.
        ///
        /// With more of it they have none. A rate that takes its place comes a little slower than
        /// it goes, and no row moves between both.
        static let calendarLeaves = 0.0...0.8
    }

    /// The heights while the days on site are open.
    enum Days {
        /// From the foot of the row of the year to the strip, which takes the space of the other
        /// calendars.
        static let stripHead = 6.0
        /// The hours are a small figure then.
        static let figure = 27.0
        static let target = 15.0
    }

    /// The heights while the settings are open.
    ///
    /// Week, month and year are three plain lines that stand on the strip.
    enum Settings {
        static let row = 27.0...31
        /// The size of the text in these lines, and how far its foot lies below their middle.
        static let text = 17.0
        static let rowText = 6.0
        /// From the line of the week to the foot of its row.
        static let weekFoot = 3.0
        /// Where there is space, the strip has this height, and where it gets tight at least that.
        static let strip = 110.0...136
        static let leastStrip = 80.0
        /// What stands above the three lines: the sentences, the line of the links below them with
        /// the space above the text, and the space between all this and the first line.
        static let sentences = 8.0
        /// The height of a line of the sentences for which the strip gives way, and how high it can
        /// be where there is less or more space.
        static let sentence = 42.0
        static let sentenceLines = 37.0...52
        static let links = 46.0
        static let rowsHead = 8.0
        /// The space above the text.
        static let textHead = 6.0
        /// The figure of the week first gets small below its label and only then comes up into the
        /// same line, each in this part of the way.
        static let shrinks = 0.12...0.72
        static let rises = 0.45...0.95
    }

    /// How the days come loose while the week opens, in parts of the way.
    enum Opening {
        /// Until here the rows go down with the finger; in the rest the days only spread.
        static let falling = 0.72
        /// How long a day takes to spread.
        static let spreading = 0.3
        /// When a first day whose row lies close to the line moves there, and when it spreads,
        /// because only then no other day is left in the line.
        static let lateFall = 0.56...0.76
        static let lateSpread = 0.74
        /// The way in points between this and the way of the other days, so that a day goes evenly
        /// from the one to the other while its row moves.
        static let lateGoes = 8.0
        /// The space in points between two days that pass each other.
        static let gap = 3.0
    }
}
