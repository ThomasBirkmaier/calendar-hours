extension Room {
    /// Returns the index line at one moment, which ends in the cursor of the strip, or nil in the
    /// column.
    ///
    /// In a page it divides month and year. In a sheet it divides both leaves, but on the way there
    /// it rises only when nothing stands in its way any more: until then it begins below the days.
    /// In a year it has the tone in which it goes on along the top of the strip to the glass.
    public func index(_ pose: Pose) -> Mark? {
        let way = arrangementWay(pose)
        guard way.index > 0 else { return nil }
        let heights = heights(pose)
        var top = max(heights.month.top, heights.othersEnd)
        if way.sheet > 0 {
            let rows = heights.strip - heightsBeforeSheet(pose).month.height
            let days = restOfPage.days.bottom.mixed(with: restOfSheet.days.bottom, way.toSheet)
            let below = max(rows, days + Design.SheetWay.indexHead)
            top = max(rows, heights.othersEnd).mixed(with: below, way.indexLeaves)
                .mixed(with: 0, way.indexRises)
        }
        let place = stripSpace(pose).cursor
        let line = Mark.Line(
            start: Spot(left: place, top: min(top, heights.strip)),
            end: Spot(left: place, top: heights.strip),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: .line, opacity: way.index)
            .turned(to: .edge, pose.year)
            .sharp(on: pixels)
    }
}
