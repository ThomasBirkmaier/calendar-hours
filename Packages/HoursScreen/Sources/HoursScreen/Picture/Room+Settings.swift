extension Room {
    /// Everything as it stands with the settings open.
    ///
    /// Where it gets tight, first the strip gives way to the sentences and then their lines.
    var settings: Heights {
        typealias Settings = Design.Settings
        // Whole points, so that the lines keep the same distance on every screen.
        let row = (Settings.row.value(at: growth) * text).rounded()
        let rows = row + row + row
        let above = (Settings.sentences * canvas.sentence + canvas.links) * text
        let room = base - rows - Settings.rowsHead - above
        let most = canvas.stripOfSettings.value(at: growth)
        var heights = rest
        heights.strip = base - room.clamped(to: Settings.leastStrip...most)
        heights.others = heights.strip
        heights.centerCalendars()
        heights.month = RowHeights(
            from: heights.strip - row - row,
            height: row,
            foot: row.half + Settings.rowText * text,
            size: Settings.text,
            text: text,
        )
        heights.year = heights.month.next
        heights.line = heights.month.top - Settings.weekFoot
        heights.headline = heights.strip - rows + heights.month.name
        heights.figure = heights.headline
        heights.figureSize = Settings.text * text
        heights.targetSize = heights.figureSize
        heights.shareSize = heights.figureSize
        return heights
    }

    /// Where the sentences of the settings scroll in the column, above the three lines with the
    /// figures.
    var sentences: Box {
        let (columns, top) = (columns(Pose()), Design.Settings.textHead)
        return Box(
            left: columns.left,
            top: top,
            width: columns.right - columns.left,
            height: footOfSentences - top,
        )
    }

    /// The height of a line of the sentences, so that all of them fit with what else stands there.
    var sentenceLine: Double {
        typealias Settings = Design.Settings
        let space = footOfSentences - canvas.links * text
        let line = (space / Settings.sentences / text).clamped(to: canvas.sentences) * text
        // Half points are sharp on every screen, and rounded up the last line would be cut.
        return (line + line).rounded(.down).half
    }

    /// The foot of the space above week, month and year, which the sentences share.
    private var footOfSentences: Double {
        settings.month.top - settings.month.height - Design.Settings.rowsHead
    }
}
