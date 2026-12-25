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
    /// They are with the week, the list of the other calendars or the events of one of them open.
    /// The texts that go meanwhile or find another place in the row go with this.
    public internal(set) var narrowing = 0.0
    /// The upper edge of the row of the other calendars.
    public internal(set) var others: Double
    /// The foot of the line of the other calendars, which rises to be the header of a list.
    public internal(set) var calendars: Double
    /// The upper edge of the strip.
    public internal(set) var strip: Double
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
            others: others.mixed(with: other.others, part),
            calendars: calendars.mixed(with: other.calendars, part),
            strip: strip.mixed(with: other.strip, part),
            text: text,
        )
    }
}

extension Heights {
    /// Creates the heights with nothing open, with a part of the space left over above each.
    init(
        above strip: Double,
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
        self.strip = strip
        self.text = text
        centerCalendars()
    }

    /// Puts the line of the other calendars on the middle of its row.
    mutating func centerCalendars() {
        calendars = (others + strip).half + Design.OtherCalendars.foot * text
    }
}
