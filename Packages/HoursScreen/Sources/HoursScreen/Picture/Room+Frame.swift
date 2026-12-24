extension Room {
    /// Returns the hairline around the figure above the strip that is open, or nil while none is.
    ///
    /// It lies on the lines between the rows and takes their place, so it is drawn after them. On
    /// its way from one figure to another one it is a box between both.
    public func frame(_ pose: Pose) -> Mark? {
        // The frame of the week comes with the finger that pulls it open.
        let week = pose.opening.part(of: Design.OpenFigure.comes)
        let share = pose.share.clamped(to: 0...1)
        let (month, year) = (max(pose.monthOpen, 0), max(pose.yearOpen, 0))
        let periods = min(month + year, 1)
        let seen = max(week, share, periods)
        guard seen > 0 else { return nil }
        // Without the hours of a month or a year, the days on site are those of the week.
        let rows = [week + max(share - periods, 0), month, year]
        let onSite = share / (share + week + max(periods - share, 0))
        let radius = Design.OpenFigure.radius
        let block = Mark.Block(
            box: outline(
                around: box(of: rows, onSite: onSite, heights(pose), columns(pose)),
                width: Design.Line.hair,
            ),
            corners: Corners(upper: radius, lower: radius),
            outline: pixels.width(Design.Line.hair),
        )
        return Mark(form: .block(block), tone: .edge, opacity: seen)
    }

    /// Returns the box of a figure, on whose edges the hairlines between the rows and columns lie.
    ///
    /// The rows say how much it is that of the week, of the month and of the year, and `onSite` how
    /// far it is the one of the days on site instead of the one of the hours.
    private func box(
        of rows: [Double],
        onSite: Double,
        _ heights: Heights,
        _ columns: Columns,
    ) -> Box {
        typealias Figure = Design.OpenFigure
        let left = Figure.side.mixed(with: columns.line, onSite)
        let right = columns.line.mixed(with: size.width - Figure.side, onSite)
        let foot = (heights.figure + Figure.foot * text).mixed(with: heights.month, onSite)
        let year = heights.month + heights.row
        let mean = { (levels: [Double]) in
            zip(levels, rows).reduce(0) { $0 + $1.0 * $1.1 } / rows.reduce(0, +)
        }
        let top = mean([heights.headline - Figure.head * text, heights.month, year])
        let bottom = mean([foot, year, year + heights.row])
        return Box(left: left, top: top, width: right - left, height: bottom - top)
    }

    /// Returns the outer edges of a line that lies on the edges of a box as every other line there
    /// does, with both of its sides between two pixels.
    private func outline(around box: Box, width: Double) -> Box {
        let half = pixels.width(width).half
        let left = pixels.side(near: box.left, width: width) - half
        let top = pixels.middle(near: box.top, width: width) - half
        return Box(
            left: left,
            top: top,
            width: pixels.side(near: box.right, width: width) + half - left,
            height: pixels.middle(near: box.bottom, width: width) + half - top,
        )
    }
}
