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
}

extension Heights {
    /// Returns the heights with the sizes of the figures on the way to those of another state.
    func mixed(withSizesOf other: Self, _ part: Double) -> Self {
        var heights = self
        heights.figureSize = figureSize.mixed(with: other.figureSize, part)
        heights.targetSize = targetSize.mixed(with: other.targetSize, part)
        heights.shareSize = shareSize.mixed(with: other.shareSize, part)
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
