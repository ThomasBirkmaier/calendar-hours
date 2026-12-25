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

    /// The height of a line of the sentences of the settings, which share the space above week,
    /// month and year.
    public var sentenceLine: Double {
        typealias Settings = Design.Settings
        let space = settings.month - settings.row - Settings.rowsHead - Settings.links * text
        let line = (space / Settings.sentences / text).clamped(to: Settings.sentenceLines) * text
        // Half points are sharp on every screen, and rounded up the last line would be cut.
        return (line + line).rounded(.down).half
    }
}

extension Heights {
    /// Returns the heights on the way to the days on site, which change nothing but the figures of
    /// the week and the strip.
    ///
    /// The rows stay where the open week has them, because its days still stand above them. For
    /// the same reason the strip only comes as far up as they leave room.
    func mixed(withDays days: Self, from rest: Self, _ part: Double) -> Self {
        var heights = self
        heights.figureSize = figureSize.mixed(with: days.figureSize, part)
        heights.targetSize = targetSize.mixed(with: days.targetSize, part)
        heights.shareSize = shareSize.mixed(with: days.shareSize, part)
        heights.strip = max(strip + (days.strip - rest.strip) * part, others)
        heights.centerCalendars()
        return heights
    }

    /// Returns the heights on the way to the list of all calendars, which only makes the rows of
    /// month and year narrow and moves what lies below them.
    ///
    /// The rows begin where the open week has them, and the strip stays below them, for the same
    /// reasons.
    func mixed(withList list: Self, from rest: Self, _ part: Double) -> Self {
        var heights = self
        heights.row = row.mixed(with: list.row, part)
        heights.rowText = rowText.mixed(with: list.rowText, part)
        heights.others = month + heights.row + heights.row
        heights.calendars += (list.calendars - rest.calendars) * part
        heights.strip = max(strip + (list.strip - rest.strip) * part, heights.others)
        return heights
    }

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
