extension WideRoom {
    private typealias Page = Design.Page

    /// Creates the page: the days below the figure, below them the line of the other calendars, and
    /// then month and year side by side.
    init(pageIn size: Size) {
        let growth = size.height.part(of: Page.heights)
        let breadth = size.width.part(of: Page.widths)
        let base = Self.base(in: size.height)
        let strip = base - Self.stripOfPage(in: size.height, grown: growth)
        let height = Page.row.value(at: growth)
        let row = RowHeights(
            from: strip - height,
            height: height,
            foot: height.half + Design.Rest.rowText,
            size: Page.rowSize.value(at: breadth),
            text: 1,
        )
        let others = row.top - Page.others.value(at: growth)
        let margin = Page.margin.value(at: breadth)
        week = Leaf(
            left: margin,
            right: size.width - margin,
            share: (size.width * Page.share).clamped(to: Page.shares),
            gap: Design.Standing.gap,
        )
        index = size.width.half.rounded()
        let space = Page.besideIndex.value(at: breadth)
        month = Leaf(inPageFrom: margin, to: index - space, grown: breadth)
        year = Leaf(inPageFrom: index + space, to: week.right, grown: breadth)
        let tallness = size.height.part(of: Page.tall)
        days = WideWeek(Page.self, in: week, until: others, grown: growth, tallness)
        heights = Heights(
            days,
            month: row,
            year: row,
            others: others...row.top,
            calendars: (others + row.top).half + Design.OtherCalendars.foot,
            strip: strip...base,
        )
    }

    private static func stripOfPage(in height: Double, grown growth: Double) -> Double {
        let more = max(height - Page.tall.lowerBound, 0) * Page.tallStrip
        return min(Page.strip.value(at: growth) + more, Page.mostStrip)
    }
}

extension Leaf {
    /// Creates the half of a page for month or year.
    init(inPageFrom left: Double, to right: Double, grown breadth: Double) {
        self.init(
            left: left,
            right: right,
            share: Design.Page.shareOfPeriod.value(at: breadth),
            gap: Design.Page.gapOfPeriod.value(at: breadth),
        )
    }
}
