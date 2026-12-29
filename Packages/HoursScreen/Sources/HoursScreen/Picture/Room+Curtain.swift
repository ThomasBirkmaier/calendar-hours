extension Room {
    private typealias Curtain = Design.Curtain

    /// Everything as it stands in a sheet with the settings open.
    ///
    /// Month and year are low rows on the strip, which gives way where the text needs it. The week
    /// and its days stay as they are.
    var settingsOfSheet: Heights {
        let tallness = size.height.part(of: Curtain.tall)
        let row =
            Curtain.row.value(at: size.height.part(of: Design.Page.heights))
            + Curtain.tallRow * tallness
        let rows = row + row + Curtain.foot
        let text = height(ofText: Curtain.sentencesOfSheet)
        var heights = restOfSheet.heights
        heights.strip = strip(below: Curtain.head + text + rows, atRest: heights)
        heights.month = RowHeights(lowFrom: heights.strip - rows, height: row)
        heights.year = heights.month.next
        return heights
    }

    /// Everything as it stands in a page with the settings open.
    ///
    /// Only the strip gives way, and month and year with the line of the other calendars go down
    /// with it.
    var settingsOfPage: Heights {
        let page = restOfPage.heights
        let text = page.line + Curtain.headOfPage + height(ofText: Curtain.sentencesOfPage)
        return page.lowered(by: strip(below: text + page.month.height, atRest: page) - page.strip)
    }

    /// Returns how far each part has given way to the settings at one moment.
    public func settingsWay(_ pose: Pose) -> SettingsWay {
        SettingsWay(pose, arrangementWay(pose))
    }

    /// Returns the least height of a text with so many sentences and the line of the links.
    private func height(ofText sentences: Int) -> Double {
        Double(sentences) * canvas.sentences.lowerBound + canvas.links
    }

    /// Returns the upper edge of the strip below something that ends at a height, as far as the
    /// strip can give way to it.
    private func strip(below foot: Double, atRest heights: Heights) -> Double {
        foot.clamped(
            to: heights.strip...max(heights.strip, heights.base - Curtain.leastStrip)
        )
    }
}

extension Heights {
    /// Returns the heights of a page with everything below its days further down.
    func lowered(by way: Double) -> Self {
        var heights = self
        for part in [\Self.month.top, \.year.top, \.strip] { heights[keyPath: part] += way }
        heights.lowerOthers(by: way)
        return heights
    }

    /// Moves the other calendars further down.
    mutating func lowerOthers(by way: Double) {
        for part in [\Self.others, \.othersEnd, \.calendars] { self[keyPath: part] += way }
    }
}

extension RowHeights {
    /// Creates the low row of a month or a year on the strip of a sheet: its text, and close below
    /// it the bars.
    init(lowFrom top: Double, height: Double) {
        typealias Curtain = Design.Curtain
        let bar = height - Curtain.bar
        let over = (height.half - Curtain.rowHead).clamped(to: Curtain.rowText)
        self.init(from: top, height: height, foot: bar - over, size: Curtain.text, text: 1)
        self.bar = bar
    }
}
