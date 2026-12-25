extension Room {
    private typealias Figure = Design.OpenFigure

    /// Returns the hairlines around the figures above the strip that are open, or nothing while
    /// none is.
    ///
    /// They lie on the lines between the rows and take their place, so they are drawn after them.
    /// One goes from figure to figure as long as these stand still. The open week has another one,
    /// which comes and goes at its place, because a way from there would lead through its days.
    public func frames(_ pose: Pose) -> [Mark] {
        let (heights, columns) = (heights(pose), columns(pose))
        let seen = 1 - pose.settings.part(of: Design.WeekChange.goesForSettings)
        return [week(pose, heights, columns), other(pose, heights, columns)]
            .compactMap { $0?.faded(to: seen) }
            .filter(\.isSeen)
    }

    /// Returns the frame of the open week, which comes with the finger that pulls it open.
    private func week(_ pose: Pose, _ heights: Heights, _ columns: Columns) -> Mark {
        let top = heights.headline - Figure.head * text
        let box = Box(
            left: Figure.side,
            top: top,
            width: columns.line - Figure.side,
            height: heights.figure + Figure.foot * text - top,
        )
        return frame(around: box, seen: pose.opening.part(of: Figure.comes))
    }

    /// Returns the frame of the hours of a month or a year and of all days on site, or nil when
    /// none of them is open.
    ///
    /// Where a cause withholds the days on site, their place is empty and has none.
    private func other(_ pose: Pose, _ heights: Heights, _ columns: Columns) -> Mark? {
        let share = pose.share.clamped(to: 0...1)
        let month = pose.monthOpen.clamped(to: 0...1)
        let year = pose.yearOpen.clamped(to: 0...1)
        let week = pose.weekOfDays
        let all = week + month + year
        guard all > 0 else { return nil }
        let onSite = share / max(share, month + year)
        let known = 1.0.mixed(with: pose.daysKnown, onSite)
        let yearTop = heights.month + heights.row
        let head = heights.headline - Figure.head * text
        let top = (week * head + month * heights.month + year * yearTop) / all
        let foot = (week * heights.month + month * yearTop + year * (yearTop + heights.row)) / all
        let left = Figure.side.mixed(with: columns.line, onSite)
        let right = columns.line.mixed(with: size.width - Figure.side, onSite)
        // That of the week reaches down beside the line, so it waits until the days are back there.
        let clear = 1 - pose.opening.part(of: Figure.daysReturn)
        return frame(
            around: Box(left: left, top: top, width: right - left, height: foot - top),
            seen: min(share * clear + month + year, 1) * known,
        )
    }

    /// Returns the line whose middle lies on the edges of a box, as every other line there does,
    /// with both of its sides between two pixels.
    private func frame(around box: Box, seen: Double) -> Mark {
        let width = pixels.width(Design.Line.hair)
        let left = pixels.middle(near: box.left, width: width) - width.half
        let top = pixels.middle(near: box.top, width: width) - width.half
        let block = Mark.Block(
            box: Box(
                left: left,
                top: top,
                width: pixels.middle(near: box.right, width: width) + width.half - left,
                height: pixels.middle(near: box.bottom, width: width) + width.half - top,
            ),
            corners: Corners(upper: Figure.radius, lower: Figure.radius),
            outline: width,
        )
        return Mark(form: .block(block), tone: .edge, opacity: seen)
    }
}
