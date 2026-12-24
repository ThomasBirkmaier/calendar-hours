extension Room {
    /// The upper edge of the strip while the days on site are open.
    var days: Double { rest.others + Design.Days.stripHead }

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
        let strip = base - room.clamped(to: Settings.leastStrip...most)
        let foot = strip - rows + row.half + Settings.textFoot * text
        return Heights(
            headline: foot,
            figure: foot,
            figureSize: Settings.text * text,
            line: strip - row - row - Settings.weekFoot,
            month: strip - row - row,
            row: row,
            others: strip,
            strip: strip,
        )
    }
}

extension Heights {
    /// Returns the heights with the strip a part of the way to another place.
    func withStrip(at top: Double, _ part: Double) -> Self {
        var heights = self
        heights.strip = strip.mixed(with: top, part)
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
