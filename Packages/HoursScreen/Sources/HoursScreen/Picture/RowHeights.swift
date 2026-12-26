/// Where a month or a year stands above the strip, and the sizes of its texts, for one state or for
/// a mix of states.
public struct RowHeights: Hashable, Sendable {
    /// The upper edge of its space.
    public internal(set) var top: Double
    /// The height of its space.
    public internal(set) var height: Double
    /// From the upper edge to the foot of the name.
    public internal(set) var name: Double
    /// From the upper edge to the foot of the hours and of the days on site.
    public internal(set) var figure: Double
    /// From the upper edge to the middle of the bars that show both.
    public internal(set) var bar: Double
    /// From the upper edge to the foot of the small texts, such as the target of today.
    public internal(set) var note: Double
    /// The size of the text of the name.
    public internal(set) var nameSize: Double
    /// The same for the hours.
    public internal(set) var figureSize: Double
    /// The same for the target behind them.
    public internal(set) var targetSize: Double
    /// The same for the days on site.
    public internal(set) var shareSize: Double
    /// How far the name stands above the hours and no longer before them, from 0 to 1.
    ///
    /// Then the hours begin at the left, and what else is told stands at the end of the line of the
    /// name.
    public internal(set) var stacked = 0.0
    /// How much of the row is seen, from 0 to 1.
    ///
    /// Where it would have to pass another one, it goes where it stands and comes where it will.
    public internal(set) var seen = 1.0

    /// How much of its height is the line at its foot for the time with the commute.
    private(set) var commute = 0.0

    /// The lower edge of its space.
    public var bottom: Double { top + height }
    /// The height that it has as long as its hours are closed.
    ///
    /// What stands in its middle keeps its place when they open.
    public var closedHeight: Double { height - commute }
    /// The same row once more, right below this one.
    var next: Self {
        var row = self
        row.top = bottom
        return row
    }

    /// Gives the row a line at its foot for the time with the commute, or a part of it.
    mutating func extend(by line: Double) {
        height += line
        commute += line
    }

    /// Returns the row with another upper edge and no higher than a height, with its texts still in
    /// its middle.
    func lowered(to most: Double, from top: Double) -> Self {
        var row = self
        row.top = top
        let way = max(height - most, 0)
        row.height -= way
        return row.raised(by: way.half)
    }

    /// Returns the row with its texts and its bars higher up in the same space.
    func raised(by way: Double) -> Self {
        var row = self
        for part in [\Self.name, \.figure, \.bar, \.note] { row[keyPath: part] -= way }
        return row
    }

    /// Returns the row where it stands or, if it reached into something below it, right above that.
    func above(_ edge: Double) -> Self {
        var row = self
        row.top = min(top, edge - height)
        return row
    }

    /// Returns the row on the way to another state, with its texts at a part of their way of their
    /// own.
    func mixed(with other: Self, _ part: Double, sizes sizePart: Double) -> Self {
        Self(
            top: top.mixed(with: other.top, part),
            height: height.mixed(with: other.height, part),
            name: name.mixed(with: other.name, part),
            figure: figure.mixed(with: other.figure, part),
            bar: bar.mixed(with: other.bar, part),
            note: note.mixed(with: other.note, part),
            nameSize: nameSize.mixed(with: other.nameSize, sizePart),
            figureSize: figureSize.mixed(with: other.figureSize, sizePart),
            targetSize: targetSize.mixed(with: other.targetSize, sizePart),
            shareSize: shareSize.mixed(with: other.shareSize, sizePart),
            stacked: stacked.mixed(with: other.stacked, part),
            seen: seen.mixed(with: other.seen, part),
            commute: commute.mixed(with: other.commute, part),
        )
    }
}

extension RowHeights {
    /// Creates a row with one line of text and the bars below it.
    ///
    /// - Parameters:
    ///   - top: The upper edge.
    ///   - height: The height of the row.
    ///   - foot: From the upper edge to the foot of the text.
    ///   - size: The size of the text.
    ///   - text: How much larger than by default the device shows text.
    init(from top: Double, height: Double, foot: Double, size: Double, text: Double) {
        self.top = top
        self.height = height
        name = foot
        figure = foot
        bar = foot + Design.Row.line * text
        note = foot + Design.Row.note * text
        nameSize = size * text
        figureSize = nameSize
        targetSize = nameSize
        shareSize = nameSize
    }
}
