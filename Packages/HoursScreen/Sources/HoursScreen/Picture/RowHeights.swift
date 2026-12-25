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

    /// The lower edge of its space.
    public var bottom: Double { top + height }
    /// The same row once more, right below this one.
    var next: Self {
        var row = self
        row.top = bottom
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
