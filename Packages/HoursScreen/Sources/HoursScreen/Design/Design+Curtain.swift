extension Design {
    /// The settings of a wide window, whose text stands behind the figures as behind a curtain.
    ///
    /// In a sheet month and year sink on the strip as low rows and uncover it on their leaf. In a
    /// page the days of the week are pressed together on the month, and it stands where they were.
    enum Curtain {
        /// From the upper edge of a sheet to the text, and in a page to there from the line of the
        /// week.
        static let head = 4.0
        static let headOfPage = 16.0
        /// So many sentences stand below one another on the leaf of a sheet and in each half of a
        /// page.
        static let sentencesOfSheet = 8
        static let sentencesOfPage = 4
        /// The part of the way on which the text comes.
        ///
        /// It is there almost at once, because the figures cover it until they have passed.
        static let comes = 0.02...0.14

        /// The rows of month and year in a sheet, and how much higher they are in a tall window.
        static let row = 32.0...44
        static let tallRow = 8.0
        static let tall = 892.0...1_148
        /// The size of their text.
        static let text = 17.0
        /// From the foot of a row to the middle of its bars, and from there to the foot of the
        /// text.
        static let bar = 6.0
        static let rowText = 11.0...15
        /// The part of the height of a row above its middle that the text leaves free.
        static let rowHead = 5.0
        /// From the last row to the strip, which gives way to the text down to its least height.
        static let foot = 8.0
        static let leastStrip = 110.0

        /// The part of the way on which the other calendars go, before the year sinks through their
        /// place.
        static let othersGo = 0.0...0.13
        /// The parts of the way on which a page loses the times above its days, their texts, and
        /// the days themselves, which are nothing but lines then.
        static let scaleGoes = 0.0...0.12
        static let wordsGo = 0.0...0.25
        static let daysGo = 0.8...1
        /// The ones on which the line at the edge of the text comes and gives way to the one above
        /// the month.
        static let edgeComes = 0.0...0.1
        static let edgeGoes = 0.9...1
    }
}
