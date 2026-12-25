extension Heights {
    /// Returns the heights on the way from the column to a page.
    ///
    /// The rows of month and year go down as when the week opens, still one below the other, and
    /// only then the year rises.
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
        let below = goal.month.height * way.room * (1 - way.rises)
        let top = month.top.mixed(with: goal.month.top - below, way.rows)
        heights.month.top = max(top, days)
        heights.year.top = heights.month.top + heights.month.height * (1 - way.rises)
        heights.putOthers(of: way.hasPlacesOfPage ? goal : self, way)
        return heights
    }

    /// Returns the heights on the way from the page to a sheet.
    func mixed(toSheet sheet: Self, _ way: ArrangementWay) -> Self {
        var heights = mixed(with: sheet, way.toSheet)
        heights.year = year.mixed(with: sheet.year, way.year, sizes: way.year)
        let last = way.hasPlacesOfSheet ? sheet : self
        heights.month = last.month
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
