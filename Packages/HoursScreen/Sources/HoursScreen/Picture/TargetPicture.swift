/// Draws the target of each week as a level line that lies behind its days.
///
/// Days that reach the target hide its line. So one look tells which weeks do not reach it: only
/// above them a line is seen.
struct TargetPicture {
    let columns: ChangingWeeks<WeekColumn>
    let scale: StripScale

    /// How much of the lines is seen, from 0 to 1, because days have no height that means hours.
    var opacity: Double { 1 - scale.share.part(of: Design.Target.goes) }
    /// Half of the width of the days of a week, which are one bar in a year.
    private var half: Double { scale.columnWidth.mixed(with: scale.barWidth, scale.year).half }

    /// Returns the marks of the target of a week.
    ///
    /// - Parameters:
    ///   - number: The number of the week.
    ///   - part: How much of the week is seen, from 0 to 1.
    /// - Returns: The line and the space that the days take from it, or nothing when the week has
    ///   no target or no hours to work.
    func marks(of number: Int, seen part: Double) -> [Mark] {
        guard let column = columns[number], let target = column.target,
            let level = level(of: number)
        else { return [] }
        let seen = part * opacity * column.targetPart * target.part(of: Design.Target.comes)
        guard seen > 0 else { return [] }
        let near = 1 - abs(Double(number) - scale.pose.week)
        // Where weeks are narrow, there is no room for ends beside the days.
        let ends =
            near.part(of: Design.Target.endsCome) * scale.width.part(of: Design.Column.sidesGrow)
        let (middle, way) = (scale.middle(of: number), half + ends * Design.Target.ends)
        let line = Mark.Line(
            start: Spot(left: middle - way, top: level),
            end: Spot(left: middle + way, top: level),
            width: Design.Line.target,
        )
        return [
            Mark(form: .line(line), tone: .soft, opacity: seen)
                .turned(to: .ink, near.part(of: Design.Label.turns)),
            // It never fades, otherwise the line would shine through days that do.
            Mark(form: .block(space(of: column, around: middle, ends)), tone: .open, opacity: 1),
        ]
    }

    /// Returns how much a week has a target, from 0 to 1.
    func part(of number: Int) -> Double { columns[number]?.seenTarget ?? 0 }

    /// Returns the height of the target of a week, or nil when it has none.
    ///
    /// The ring of the cursor stands there also when nothing is to be done, clear of the line on
    /// which the columns stand.
    func level(of number: Int) -> Double? {
        columns[number]?.target
            .map { hours in
                scale.base - max(scale.height(of: hours), Design.Target.lowest)
            }
    }

    /// Returns the space of the days of a week, and above them half of the width of the line, so
    /// that it touches them nowhere.
    ///
    /// Its corners are as round as those of the days only where the line has ends, which then
    /// lead up to them. Elsewhere days that just reach the target leave nothing of it.
    private func space(
        of column: WeekColumn,
        around middle: Double,
        _ ends: Double,
    ) -> Mark.Block {
        let air = scale.pixels.width(Design.Line.target).half
        let reached = column.reachesTarget ? column.target ?? 0 : 0
        let height = scale.height(of: max(column.hours, reached)) + air
        return Mark.Block(
            box: Box(
                left: middle - half,
                top: scale.base - height,
                width: half + half,
                height: height,
            ),
            corners: Corners(upper: ends * scale.columnRadius, lower: 0),
            outline: nil,
        )
    }
}
