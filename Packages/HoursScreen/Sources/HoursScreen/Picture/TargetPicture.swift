/// Draws the target of each week as a level line that lies behind its days.
///
/// Days that reach the target hide its line. So one look tells which weeks do not reach it: only
/// above them a line is seen.
struct TargetPicture {
    /// A column in front of a line.
    struct Layer {
        let week: ColumnPicture
        /// The forms of its days, what lies behind first.
        let bodies: [ColumnPicture.Body]

        /// The marks of its days.
        var days: [Mark] { bodies.flatMap(\.marks) }

        init(_ week: ColumnPicture) {
            self.week = week
            bodies = week.bodies
        }
    }

    let columns: ChangingWeeks<WeekColumn>
    let scale: StripScale
    /// Whether the rims of the glass bend what lies below them.
    var isBent = true

    /// How much of the lines is seen, from 0 to 1, because days have no height that means hours.
    var opacity: Double { 1 - scale.share.part(of: Design.Target.goes) }
    /// The pixels between which the sides of the days lie.
    private var sides: Pixels {
        isBent ? Bend(RunnerShape(on: scale), on: scale).between(scale.pixels) : scale.pixels
    }
    /// Half of the width of the days of a week, which can be one bar in a year.
    private var half: Double { scale.columnWidth.mixed(with: scale.barWidth, scale.melting).half }
    /// Half of what they hide of a line, which is as wide as this bar before much of it is seen.
    private var hiding: Double {
        let part = scale.melting.part(of: Design.Target.barHides)
        return max(scale.columnWidth.mixed(with: scale.barWidth, part).half, half)
    }
    /// How thick a line is of which all is seen.
    private var whole: Double { scale.pixels.width(scale.space.canvas.targetLine) }
    /// What stays free between the days and a line, in whole pixels.
    ///
    /// Line and days find their pixels by themselves, so it can be one more or less, but where it
    /// is only one it is never less.
    private var air: Double { scale.pixels.width(whole.half) }

    /// Returns the marks of the target of a week.
    ///
    /// Where a column gives way to another one, each has its own line and hides those of both as
    /// far as it is seen. So the line comes or goes as evenly as they do.
    ///
    /// - Parameters:
    ///   - number: The number of the week.
    ///   - layers: Its columns, whose days can be on their way into the grid.
    ///   - part: How much of the week is seen, from 0 to 1.
    /// - Returns: The lines and the spaces that the days take from them, or nothing when the week
    ///   has no target or no hours to work.
    func marks(of number: Int, behind layers: [Layer], seen part: Double) -> [Mark] {
        guard let column = columns[number], let target = column.target,
            let level = level(of: number)
        else { return [] }
        let seen = part * opacity * column.targetPart * target.part(of: Design.Target.comes)
        guard seen > 0 else { return [] }
        let marks = layers.map { marks(at: level, behind: $0) }
        return marks.map { $0.line.faded(to: seen) } + marks.flatMap(\.spaces)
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

    /// Returns the middle of a line that is seen whole at a height, around which the ring of the
    /// cursor stands.
    func middle(at level: Double) -> Double {
        scale.pixels.edge(near: level - air) + whole.half
    }

    /// Returns how far the middle of the line above a week has gone up, because the days leave less
    /// room for it.
    ///
    /// The ring of the cursor goes with it.
    func lift(of number: Int) -> Double {
        guard let column = columns[number], let level = level(of: number) else { return 0 }
        let line = rest(from: level - air, above: column)
        return line.lift + (whole - line.thick).half
    }
}

extension TargetPicture {
    /// How much of the ends has room beside the days of the week that is read, from 0 to 1.
    ///
    /// On a phone there is less of it where weeks are narrow. The glass of a wide window makes room
    /// for itself, so there the ends go on until they are seen near its edge.
    private var room: Double {
        let part = scale.width.part(of: Design.Column.radiusGrows)
        guard scale.space.wide > 0 else { return part }
        let (glass, clear) = (RunnerShape(on: scale), Design.WideYear.endsClear)
        let reach =
            isBent ? Bend(glass, on: scale).reach(clear: clear) : glass.box.width.half - clear
        let ends = ((reach - half) / Design.Target.ends).clamped(to: 0...1)
        return part.mixed(with: ends, scale.space.wide)
    }

    /// Returns the line at a height behind a column, and the spaces that its days take from it.
    ///
    /// While the days of a year come out of their bar, they rise before much of them is seen. So
    /// they hide only as much of the line as is seen of them, and it goes as evenly as the bar.
    private func marks(at level: Double, behind layer: Layer) -> (line: Mark, spaces: [Mark]) {
        let near = 1 - abs(Double(layer.week.number) - scale.pose.week)
        let come = near.part(of: Design.Target.endsCome)
        let ends = come > 0 ? come * room : 0
        let (middle, upper, column) = (layer.week.middle, level - air, layer.week.column)
        let feet = layer.bodies.map { foot(below: top(of: $0.marks), column, upper) }
        let front = rest(from: upper, above: column)
        let thick = scale.pixels.width(front.thick)
        // It goes up by a whole pixel at once. With a part of one, every frame would decide anew
        // whether the days hide it.
        let edge = upper - scale.pixels.edge(near: front.lift)
        let line = line(from: edge, thick, around: middle, ends)
            .turned(to: .ink, max(near.part(of: Design.Label.turns), layer.week.pointer))
        let corners = layer.bodies.map { ends > 0 ? corner(of: $0.marks) : 0 }
        let spaces = zip(corners, feet)
            .map { corner, foot in
                let left = rest(from: upper, to: foot, 0)
                let start = foot > upper ? max(foot, upper - left.lift + left.thick) : foot
                // Ends that reach further down than this keep clear of the days beside them.
                let isBeside =
                    scale.pixels.edge(near: edge) + thick
                    > scale.pixels.edge(near: start) + scale.pixels.width(0).half
                return space(from: start, around: middle, isBeside ? ends : 0, corner)
            }
        // The one in front hides the line as a whole, the other one as far as it is seen.
        let parts = layer.bodies.dropLast().map(\.seen) + [layer.week.seen]
        return (line.faded(to: layer.week.seen), zip(spaces, parts).map { $0.faded(to: $1) })
    }

    /// Returns what is left of a line with its upper edge at a height above a column.
    ///
    /// The hours decide and not the days, which leave their height on the way into the grid.
    /// Otherwise the line would get thinner at once as they rise past it.
    private func rest(
        from upper: Double,
        above column: WeekColumn,
    ) -> (lift: Double, thick: Double) {
        let foot = scale.base - scale.height(of: column.hours) - air
        return rest(from: upper, to: foot, column.reached)
    }

    /// Returns where the space of the days of a column begins, which end at a height.
    ///
    /// Days that reach the target hide the line, also when a pixel is missing. While a change leads
    /// there or away, they do so on the half of the way that lies nearer to this.
    private func foot(below top: Double, _ column: WeekColumn, _ upper: Double) -> Double {
        let foot = top - air
        let isNear = column.reached.rounded() > 0 && foot < upper + scale.pixels.width(0)
        return column.reachesTarget || isNear ? min(foot, upper) : foot
    }

    /// Returns where the highest of some days ends, on its way into the grid as well.
    private func top(of days: [Mark]) -> Double {
        days.reduce(scale.base) { top, day in
            if case .block(let block) = day.form { min(top, block.box.top) } else { top }
        }
    }

    /// Returns how round the space beside some days is: like the highest of them, whose corners are
    /// small when it is short.
    ///
    /// A lower one has a say as well, by how far it lies below, so that nothing leaps and no day is
    /// touched while two of them pass one another.
    private func corner(of days: [Mark]) -> Double {
        let blocks = days.compactMap { day in
            if case .block(let block) = day.form { block.sharp(on: scale.pixels) } else { nil }
        }
        let top = blocks.map(\.box.top).min() ?? 0
        return blocks.map { $0.corners.upper + $0.box.top - top }.min() ?? 0
    }

    /// Returns what is left of a line with its upper edge at one height, while the space of the
    /// days begins at another one.
    ///
    /// A line that this space would cut is thinner from end to end, and always has a pixel. Where
    /// the days keep no more than one free, it goes up by this pixel. Of a week that reaches its
    /// target only the ends are seen, so there the line is whole. While a change leads from the one
    /// to the other, it goes evenly between both.
    ///
    /// Only what lies between both heights counts, not the pixels in which they lie. While both
    /// move, these would make the line thicker and thinner again in turn.
    private func rest(
        from upper: Double,
        to foot: Double,
        _ reached: Double,
    ) -> (lift: Double, thick: Double) {
        let (pixels, pixel) = (scale.pixels, scale.pixels.width(0))
        // Where the days keep only one pixel free, no part of another one is given to the line.
        let isTight = air <= pixel
        let height = foot - upper - (isTight ? pixel.half : 0)
        let isInTheWay = isTight && foot > upper && pixels.edge(near: height) <= 0
        // On the way to the target the line gets whole pixels only once, when it is drawn.
        let isOnTheWay = reached > 0 && reached < 1
        let free = isOnTheWay ? height : pixels.edge(near: height)
        return (
            (isInTheWay ? pixel : 0).mixed(with: 0, reached),
            free.clamped(to: pixel...whole).mixed(with: whole, reached),
        )
    }

    /// Returns the line below its upper edge, with a part of its ends.
    private func line(
        from upper: Double,
        _ thick: Double,
        around middle: Double,
        _ ends: Double,
    ) -> Mark {
        let (level, way) = (upper + thick.half, half + ends * Design.Target.ends)
        let line = Mark.Line(
            start: Spot(left: middle - way, top: level),
            end: Spot(left: middle + way, top: level),
            width: thick,
        )
        return Mark(form: .line(line), tone: .soft, opacity: 1)
    }

    /// Returns the space of the days, which takes away what lies behind it.
    ///
    /// It is as wide as they are. Only where the line goes on beside them with a part of its ends,
    /// it keeps these clear of the days and is round beside their corners. It is measured from
    /// where the days are seen, because a rim of the glass can begin between both.
    private func space(
        from upper: Double,
        around middle: Double,
        _ ends: Double,
        _ corner: Double,
    ) -> Mark {
        let (side, pixels) = (ends > 0 ? air : 0, sides)
        let left = pixels.side(near: middle - hiding)
        let right = pixels.side(near: middle + hiding)
        let block = Mark.Block(
            box: Box(
                left: left - side,
                top: upper,
                width: right - left + side + side,
                height: scale.base - upper,
            ),
            corners: Corners(upper: ends * corner + side, lower: 0),
            outline: nil,
        )
        // It does not fade with the line, otherwise this would shine through the days.
        return Mark(form: .block(block), tone: .open, opacity: 1)
    }
}
