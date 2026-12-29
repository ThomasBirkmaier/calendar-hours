extension Design {
    /// What the column and the strip stand in, with the numbers that differ for this reason.
    protocol Canvas {
        /// The heights and the widths of a small and of a large one.
        static var heights: ClosedRange<Double> { get }
        static var widths: ClosedRange<Double> { get }

        /// The foot of the headline, or without one that of the words above the days on site.
        static var headline: Double { get }
        /// From there to the top of the figure.
        static var figureHead: Double { get }
        /// The rows of the month and of the year.
        static var row: Double { get }
        /// The row of the other calendars.
        static var others: Double { get }
        static var strip: ClosedRange<Double> { get }
        /// What lies below the dates and months under the strip.
        static var bottom: ClosedRange<Double> { get }
        /// The space above the grid of days, in which the pointer of a window has its label.
        static var gridHead: Double { get }
        /// How many times as high as its corner a day of this grid is at least, or 0 where it is
        /// never so low that it would turn into a pill.
        static var cellOverRadius: Double { get }
        /// The width of the target line on the strip.
        static var targetLine: Double { get }

        /// The parts of the space left over that go above each of these, and into each row.
        static var airOfHeadline: Double { get }
        static var airOfFigure: Double { get }
        static var airOfLine: Double { get }
        static var airOfMonth: Double { get }
        static var airOfRow: Double { get }
        /// The most space that goes there and not into the strip.
        static var mostAir: Double { get }

        /// The part of the space left over that stays above the headline while the week is open.
        static var openAir: Double { get }
        /// From the headline to the foot of the figure while the week is open.
        static var openFigure: Double { get }
        /// From there to the first day, with the times of day between them.
        static var openDays: Double { get }

        /// The heights of the strip with the settings open where there is space.
        static var stripOfSettings: ClosedRange<Double> { get }
        /// The height of a line of their sentences for which the strip gives way, and how high it
        /// can be where there is less or more space.
        static var sentence: Double { get }
        static var sentences: ClosedRange<Double> { get }
        /// The line of the links below the sentences, with the space above the text.
        static var links: Double { get }

        /// The part of the rest of the width that the days on site take beyond a large one.
        static var wider: Double { get }
    }

    /// A whole screen, with name and dates of the week as a headline above the figures and with
    /// buttons at its foot.
    enum Screen: Canvas {
        static let heights = 620.0...840
        static let widths = 402.0...420
        static let headline = 27.0
        static let figureHead = 15.0
        static let row = 62.0
        static let others = 44.0
        static let strip = 164.0...226
        static let bottom = 62.0...70
        static let gridHead = 10.0
        static let cellOverRadius = 0.0
        static let targetLine = Line.target
        static let airOfHeadline = 0.06
        static let airOfFigure = 0.09
        static let airOfLine = 0.1
        static let airOfMonth = 0.15
        static let airOfRow = 0.19
        /// With more, the row of the month would lie so low at rest that it had to go up when the
        /// week opens.
        static let mostAir = 265.0
        static let openAir = airOfHeadline
        static let openFigure = 46.0
        static let openDays = 42.0
        static let stripOfSettings = 110.0...136
        static let sentence = 42.0
        static let sentences = 37.0...52
        static let links = 46.0
        static let wider = 0.0
    }

    /// A window with name and dates of the week in its title bar and without buttons at its foot.
    enum Window: Canvas {
        static let heights = 588.0...808
        static let widths = 400.0...440
        static let headline = 19.0
        static let figureHead = -11.0
        static let row = 60.0
        static let others = 42.0
        static let strip = 164.0...244
        static let bottom = 9.0...14
        static let gridHead = 20.0
        static let cellOverRadius = 2.8
        /// Two pixels where a point has two of them, and the one of a phone would have three.
        static let targetLine = 1.2
        static let airOfHeadline = 0.12
        static let airOfFigure = 0.0
        static let airOfLine = 0.1
        static let airOfMonth = 0.15
        static let airOfRow = 0.22
        static let mostAir = Double.infinity
        static let openAir = 0.0
        static let openFigure = 27.0
        static let openDays = 44.0
        /// The one at rest, because a pointer needs less space for the sentences.
        static let stripOfSettings = strip
        static let sentence = 34.0
        static let sentences = 33.0...50
        static let links = 42.0
        static let wider = 0.17
    }
}

extension Design.Canvas {
    /// The part of the space left over that goes above the row of the month.
    static var airAboveMonth: Double { airOfHeadline + airOfFigure + airOfLine + airOfMonth }

    /// The height of everything above the strip but the figure.
    static var texts: Double {
        headline + figureHead + Design.Rest.lineHead + Design.Rest.monthHead + row + row + others
    }
}
