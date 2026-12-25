extension Heights {
    /// Returns the heights on the way from the column to a page.
    ///
    /// The rows of month and year go down as when the week opens, still one below the other, and
    /// only then the year rises. Neither ever reaches into the days above them or into the strip.
    ///
    /// - Parameters:
    ///   - page: The page at rest.
    ///   - open: The column with the week open, which is what a window without room for a page
    ///     shows of one.
    ///   - days: The end of the days on their way, above which month and year never go.
    ///   - way: How far each part has gone.
    /// - Returns: The heights, of which each has gone its own part.
    func mixed(
        toPage page: Self,
        orOpen open: Self,
        below days: Double,
        _ way: ArrangementWay,
    ) -> Self {
        let goal = open.mixed(with: page, way.room)
        var heights = mixed(with: goal, way.rows)
        let aside = goal.month.height * way.room * (1 - way.rises)
        let top = max(month.top.mixed(with: goal.month.top - aside, way.rows), days)
        // What lies between the days and the strip is for both rows as long as one of them stands
        // below the other.
        let below = 1 - way.rises
        let most = (heights.strip - top) / (1 + below)
        heights.month = heights.month.lowered(to: most, from: top)
        heights.year = heights.year.lowered(to: most, from: top + heights.month.height * below)
        heights.putOthers(of: way.hasPlacesOfPage ? goal : self, way)
        return heights
    }

    /// Returns the heights on the way from the page to a sheet.
    func mixed(toSheet sheet: Self, _ way: ArrangementWay) -> Self {
        var heights = mixed(with: sheet, way.toSheet)
        // The strip gets higher before the year rises, so it takes the rows on it along.
        let strip = heights.strip
        heights.year = year.mixed(with: sheet.year, way.year, sizes: way.year).above(strip)
        let last = way.hasPlacesOfSheet ? sheet : self
        heights.month = last.month.above(strip)
        heights.month.seen = way.monthSeen
        heights.putOthers(of: last, way)
        return heights
    }

    /// Puts the other calendars where they stand in an arrangement.
    private mutating func putOthers(of last: Self, _ way: ArrangementWay) {
        (others, othersEnd, calendars) = (last.others, last.othersEnd, last.calendars)
        (othersSeen, notes) = (way.othersSeen, way.notes)
    }
}
