extension Room {
    private typealias Figure = Design.OpenFigure

    /// Returns the hairlines around the figures above the strip that are open, or nothing while
    /// none is.
    ///
    /// They lie on the lines between the rows and take their place, so they are drawn after them.
    /// One goes from figure to figure as long as these stand still. The open week has another one,
    /// which comes and goes at its place, because a way from there would lead through its days.
    /// When somebody stops using days on site, their frame leaves with them, and the hours of the
    /// same month or year have one of their own.
    public func frames(_ pose: Pose) -> [Mark] {
        let (heights, columns) = (heights(pose), columns(pose))
        let seen = 1 - pose.settings.part(of: Design.WeekChange.goesForSettings)
        return ([week(pose, heights, columns)] + others(pose, heights, columns))
            .map { $0.faded(to: seen) }
            .filter(\.isSeen)
    }

    /// Where the frame of the hours ends: at the hairline beside the days on site or, without them,
    /// as far from the edge of the screen as it begins.
    private func end(_ columns: Columns) -> Double {
        min(columns.line, size.width - Figure.side)
    }

    /// Returns the frame of the open week, which comes with the finger that pulls it open.
    private func week(_ pose: Pose, _ heights: Heights, _ columns: Columns) -> Mark {
        let top = heights.headline - Figure.head * text
        let foot = heights.figure + Figure.foot * text + lineOfCommute(onSite: pose.onSite)
        let box = Box(
            left: Figure.side,
            top: top,
            width: end(columns) - Figure.side,
            height: foot - top,
        )
        return frame(around: box, seen: pose.opening.part(of: Figure.comes))
    }

    /// Returns the frame of the hours of a month or a year and of all days on site, or nothing when
    /// none of them is open.
    ///
    /// Where a cause withholds the days on site, their place is empty and has none.
    private func others(_ pose: Pose, _ heights: Heights, _ columns: Columns) -> [Mark] {
        let share = pose.share.clamped(to: 0...1)
        let month = pose.monthOpen.clamped(to: 0...1)
        let year = pose.yearOpen.clamped(to: 0...1)
        let week = pose.weekOfDays
        let all = week + month + year
        guard all > 0 else { return [] }
        let head = heights.headline - Figure.head * text
        let top = (week * head + month * heights.month + year * heights.year) / all
        let foot = (week * heights.month + month * heights.year + year * heights.others) / all
        // That of the week reaches down beside the line, so it waits until the days are back there.
        let rate = share * (1 - pose.opening.part(of: Figure.daysReturn))
        let hours = month + year
        let frame = { (left: Double, right: Double, seen: Double) in
            let box = Box(left: left, top: top, width: right - left, height: foot - top)
            return self.frame(around: box, seen: seen)
        }
        let (start, end) = (Figure.side, end(columns))
        guard pose.onSite == 1 else {
            // One that went from the one to the other would run through the texts between them.
            // When a rate opens or closes within half a second of this change, one that is still
            // on such a way gives way to both at once, or both to one.
            let edge = columns.shareEnd + Design.Columns.margin - Figure.side
            return [
                frame(columns.line, edge, rate * pose.daysKnown),
                frame(start, end, hours * (1 - share)),
            ]
        }
        let onSite = share / max(share, hours)
        let left = start.mixed(with: columns.line, onSite)
        let right = end.mixed(with: size.width - Figure.side, onSite)
        let known = 1.0.mixed(with: pose.daysKnown, onSite)
        return [frame(left, right, min(rate + hours, 1) * known)]
    }

    /// Returns the line whose middle lies on the edges of a box, as every other line there does,
    /// with both of its sides between two pixels.
    private func frame(around box: Box, seen: Double) -> Mark {
        let width = pixels.width(Design.Line.hair)
        let left = pixels.side(near: box.left, width: width) - width.half
        let top = pixels.middle(near: box.top, width: width) - width.half
        let block = Mark.Block(
            box: Box(
                left: left,
                top: top,
                width: pixels.side(near: box.right, width: width) + width.half - left,
                height: pixels.middle(near: box.bottom, width: width) + width.half - top,
            ),
            corners: Corners(upper: Figure.radius, lower: Figure.radius),
            outline: width,
        )
        return Mark(form: .block(block), tone: .edge, opacity: seen)
    }
}
