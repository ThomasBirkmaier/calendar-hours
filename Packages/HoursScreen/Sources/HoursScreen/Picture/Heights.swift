/// The heights at which the parts of the screen lie and the sizes of its figures, for one state or
/// for a mix of states.
public struct Heights: Hashable, Sendable {
    /// The foot of the headline, or of the label of the week while the settings are open.
    public internal(set) var headline: Double
    /// The foot of the figures of the week.
    public internal(set) var figure: Double
    /// The size of the text in which the hours of the week are written.
    public internal(set) var figureSize: Double
    /// The same for the target beside them.
    public internal(set) var targetSize: Double
    /// The same for the days on site.
    public internal(set) var shareSize: Double
    /// The middle of the line of the week.
    public internal(set) var line: Double
    /// The row of the month.
    public internal(set) var month: RowHeights
    /// The row of the year.
    public internal(set) var year: RowHeights
    /// How far the rows of month and year are narrow, from 0 to 1.
    ///
    /// They are with the week, the list of the other calendars or the titles of one of them or of
    /// the work open.
    /// The texts that go meanwhile or find another place in the row go with this.
    public internal(set) var narrowing = 0.0
    /// How far the week is open as in a column, from 0 to 1 and a little beyond.
    ///
    /// What has a place only while the days lie in their line goes with this: the bar of the days
    /// on site and the other calendars. Where a page or a sheet has its days for good it is 0, and
    /// in a window that has got too narrow for them at once it tells how much room they lack.
    public internal(set) var opened = 0.0
    /// The upper edge of the space of the other calendars.
    public internal(set) var others: Double
    /// Its lower edge, which in a page is not the strip but the month.
    var othersEnd: Double
    /// How much of the other calendars is seen, from 0 to 1.
    ///
    /// On the way to another arrangement they go where they stand and come where they will.
    public internal(set) var othersSeen = 1.0
    /// The foot of the line of the other calendars, which rises to be the header of a list, or
    /// that of the first of their lines.
    public internal(set) var calendars: Double
    /// How much is seen of the words that tell the target up to today in a month or a year, from 0
    /// to 1, because they wait while these are on the way to another arrangement.
    public internal(set) var notes = 1.0
    /// The upper edge of the strip.
    public internal(set) var strip: Double
    /// The line on which its columns stand.
    public internal(set) var base: Double
    /// How much larger than by default the device shows text.
    let text: Double

    /// Returns the heights on the way to another state.
    func mixed(with other: Self, _ part: Double) -> Self {
        mixed(with: other, part, figure: part)
    }

    /// Returns the heights on the way to another state, with the figures at a part of their way of
    /// their own.
    func mixed(with other: Self, _ part: Double, figure figurePart: Double) -> Self {
        Self(
            headline: headline.mixed(with: other.headline, part),
            figure: figure.mixed(with: other.figure, figurePart),
            figureSize: figureSize.mixed(with: other.figureSize, figurePart),
            targetSize: targetSize.mixed(with: other.targetSize, figurePart),
            shareSize: shareSize.mixed(with: other.shareSize, figurePart),
            line: line.mixed(with: other.line, part),
            month: month.mixed(with: other.month, part, sizes: part),
            year: year.mixed(with: other.year, part, sizes: part),
            narrowing: narrowing.mixed(with: other.narrowing, part),
            opened: opened.mixed(with: other.opened, part),
            others: others.mixed(with: other.others, part),
            othersEnd: othersEnd.mixed(with: other.othersEnd, part),
            othersSeen: othersSeen.mixed(with: other.othersSeen, part),
            calendars: calendars.mixed(with: other.calendars, part),
            notes: notes.mixed(with: other.notes, part),
            strip: strip.mixed(with: other.strip, part),
            base: base.mixed(with: other.base, part),
            text: text,
        )
    }
}

extension Heights {
    /// Creates the heights with nothing open, with a part of the space left over above each.
    init(
        above strip: ClosedRange<Double>,
        figure size: Double,
        text: Double,
        air: Double,
        in canvas: any Design.Canvas.Type,
    ) {
        typealias Rest = Design.Rest
        headline = canvas.headline * text + air * canvas.airOfHeadline
        let head = headline + canvas.figureHead * text + air * canvas.airOfFigure
        figureSize = size
        targetSize = Rest.target * text
        shareSize = Rest.share * text
        figure = head + size * Rest.digit
        line = figure + Rest.lineHead * text + air * canvas.airOfLine
        let row = canvas.row * text + air * canvas.airOfRow
        month = RowHeights(
            from: line + Rest.monthHead * text + air * canvas.airOfMonth,
            height: row,
            foot: row.half + Rest.rowText * text,
            size: Rest.rowSize,
            text: text,
        )
        year = month.next
        others = year.bottom
        calendars = others
        self.strip = strip.lowerBound
        othersEnd = self.strip
        base = strip.upperBound
        self.text = text
        centerCalendars()
    }

    /// Creates the heights of a window in which the days of the week always stand.
    ///
    /// - Parameters:
    ///   - week: The figure of the week with its days.
    ///   - month: The row of the month.
    ///   - year: The row of the year.
    ///   - others: From the upper to the lower edge of the other calendars.
    ///   - calendars: The foot of the first of their lines.
    ///   - strip: From the upper edge of the strip to the line of its columns.
    init(
        _ week: WideWeek,
        month: RowHeights,
        year: RowHeights,
        others: ClosedRange<Double>,
        calendars: Double,
        strip: ClosedRange<Double>,
    ) {
        headline = week.headline
        figure = week.figure
        figureSize = week.size
        targetSize = Design.Rest.target
        shareSize = Design.Standing.share
        line = week.line
        (self.month, self.year) = (month, year)
        self.others = others.lowerBound
        othersEnd = others.upperBound
        self.calendars = calendars
        self.strip = strip.lowerBound
        base = strip.upperBound
        text = 1
    }

    /// Lets the row of the other calendars end at the strip, with their line on its middle.
    mutating func centerCalendars() {
        othersEnd = strip
        calendars = (others + strip).half + Design.OtherCalendars.foot * text
    }
}
