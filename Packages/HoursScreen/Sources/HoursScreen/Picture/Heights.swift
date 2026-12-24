/// The heights at which the parts of the screen lie, for one state or for a mix of states.
public struct Heights: Hashable, Sendable {
    /// The foot of the headline, or of the label of the week while the settings are open.
    public let headline: Double
    /// The foot of the figure of the week.
    public internal(set) var figure: Double
    /// The size of the text in which the figure of the week is written.
    public let figureSize: Double
    /// The middle of the line of the week.
    public let line: Double
    /// The upper edge of the row of the month.
    public let month: Double
    /// The height of the rows of month and year.
    public let row: Double
    /// The upper edge of the row of the other calendars.
    public let others: Double
    /// The upper edge of the strip.
    public internal(set) var strip: Double

    /// Returns the heights on the way to another state, with the figure at a part of its way of
    /// its own.
    func mixed(with other: Self, _ part: Double, figure figurePart: Double) -> Self {
        Self(
            headline: headline.mixed(with: other.headline, part),
            figure: figure.mixed(with: other.figure, figurePart),
            figureSize: figureSize.mixed(with: other.figureSize, figurePart),
            line: line.mixed(with: other.line, part),
            month: month.mixed(with: other.month, part),
            row: row.mixed(with: other.row, part),
            others: others.mixed(with: other.others, part),
            strip: strip.mixed(with: other.strip, part),
        )
    }
}
