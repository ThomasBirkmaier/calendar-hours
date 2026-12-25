extension Room {
    /// Everything as it stands with the days on site open.
    ///
    /// The strip takes the space of the other calendars, and the days on site are the large figure.
    var days: Heights {
        typealias Days = Design.Days
        let columns = Columns(width: size.width, open: 1)
        let space = columns.right - columns.share
        var heights = rest
        heights.strip = rest.others + Days.stripHead
        heights.centerCalendars()
        heights.figureSize = Days.figure * text
        heights.targetSize = Days.target * text
        heights.shareSize = min(rest.figureSize, space / Design.Figure.share)
        return heights
    }

    /// Everything as it stands with the settings open.
    ///
    /// Where it gets tight, first the strip gives way to the sentences and then their lines.
    var settings: Heights {
        typealias Settings = Design.Settings
        // Whole points, so that the lines keep the same distance on every screen.
        let row = (Settings.row.value(at: growth) * text).rounded()
        let rows = row + row + row
        let above = (Settings.sentences * Settings.sentence + Settings.links) * text
        let room = base - rows - Settings.rowsHead - above
        let most = Settings.strip.value(at: growth)
        var heights = rest
        heights.strip = base - room.clamped(to: Settings.leastStrip...most)
        heights.others = heights.strip
        heights.centerCalendars()
        heights.row = row
        heights.rowText = row.half + Settings.rowText * text
        heights.month = heights.strip - row - row
        heights.line = heights.month - Settings.weekFoot
        heights.headline = heights.strip - rows + heights.rowText
        heights.figure = heights.headline
        heights.figureSize = Settings.text * text
        heights.targetSize = heights.figureSize
        heights.shareSize = heights.figureSize
        return heights
    }
}

extension Heights {
    /// Returns the heights on the way to the settings, where the figure of the week comes into the
    /// line of its label.
    func mixed(withSettings settings: Self, _ part: Double) -> Self {
        typealias Settings = Design.Settings
        var heights = mixed(with: settings, part, figure: part.part(of: Settings.shrinks).eased)
        let rises = part.part(of: Settings.rises).eased
        // Until it rises, it keeps its distance from the label.
        let way = heights.headline - headline - (figure - headline) * rises
        heights.figure = figure + way
        return heights
    }
}
