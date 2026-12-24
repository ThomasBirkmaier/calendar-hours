import HoursCore

/// Draws one week of the strip: days as a column of hours, as a grid of days, or between both.
struct ColumnPicture {
    let column: WeekColumn
    let number: Int
    let scale: StripScale

    /// How far the hours have turned into days, from 0 to 1, without the swing beyond the ends.
    private var share: Double { scale.pose.share.clamped(to: 0...1) }
    private var pointsPerHour: Double {
        max(scale.frame.height - Design.Strip.head, 0) / scale.pose.hours
    }
    /// The middle of the week.
    private var middle: Double { scale.middle(of: number) }
    /// How far the days have grown from their finest to their full form.
    private var growth: Double { scale.width.part(of: Design.Column.weeks) }
    /// The width of every block.
    private var width: Double { scale.width - Design.Column.sides.value(at: growth) }

    /// Returns the marks of the week, what lies behind first.
    func marks() -> [Mark] {
        let blocks = blocks()
        // A day that passes others on its way into the grid does so behind them.
        let days = [true, false]
            .flatMap { passes in blocks.filter { column.passes($0.day) == passes } }
        return days.map(\.mark) + column.days.compactMap(dot) + [column.target].compactMap(line)
    }

    /// Returns the blocks of the days with hours from the foot of the column to its top.
    private func blocks() -> [(day: WeekColumn.Entry, mark: Mark)] {
        let stack = column.stack
        let gap = Design.Column.gap.value(at: growth)
        var foot = scale.base
        return stack.enumerated()
            .map { index, entry in
                let height = entry.hours * pointsPerHour
                foot -= height
                // Only between two days there is a gap, and a short day gives less to it.
                let side = min(gap, max(height - Design.Column.leastBlock, 0)).half
                let above = index + 1 < stack.count ? side : 0
                let below = index > 0 ? side : 0
                return (
                    entry, block(of: entry, from: foot + above, height: height - above - below),
                )
            }
    }

    /// Returns the line over the week at the height of its target, if it has one.
    private func line(at target: Double?) -> Mark? {
        target.map { hours in
            let level = scale.base - hours * pointsPerHour
            return Mark(
                form: .line(
                    Spot(left: middle - scale.width.half, top: level),
                    Spot(left: middle + scale.width.half, top: level),
                    width: Design.Strip.targetLine,
                ),
                tone: .ink,
                opacity: 1 - share,
            )
        }
    }

    /// Returns the block of a day that has a place in the column.
    private func block(of entry: WeekColumn.Entry, from top: Double, height: Double) -> Mark {
        // Such a day fades over instead, and changes its place while it cannot be seen.
        let passes = column.passes(entry)
        let part = passes ? share.rounded() : share
        let cell = min(scale.row - Design.Column.rowGap, Design.Column.highestCell)
        let cellTop = scale.level(of: entry.weekday) - cell.half
        let box = Box(
            left: middle - width.half,
            top: top.mixed(with: cellTop, part),
            width: width,
            height: height.mixed(with: cell, part),
        )
        let radius = Design.Column.radius.value(at: growth)
        let cellRadius = Design.Column.cellRadius.value(at: growth)
        return Mark(
            form: .block(
                box,
                radius: radius.mixed(with: cellRadius, part),
                isFilled: entry.isOnSite,
            ),
            tone: entry.isOnSite ? .site : .home,
            opacity: (passes ? abs(share + share - 1) : 1) * (entry.isWorked ? 1 : 1 - share),
        )
    }

    /// Returns the dot of a weekday that has no block in the grid, or nil for every other day.
    private func dot(of entry: WeekColumn.Entry) -> Mark? {
        guard entry.weekday.isWorkingDay, !entry.isWorked else { return nil }
        let place = Spot(left: middle, top: scale.level(of: entry.weekday))
        let radius =
            entry.isOff ? Design.Column.dot.value(at: growth) : Design.Column.smallDot
        return Mark(form: .dot(place, radius: radius), tone: .soft, opacity: share)
    }
}

extension WeekColumn.Entry {
    /// Whether the day has a block in the grid of days.
    ///
    /// A day off has none, whatever was done on it, because it counts as a day off. Without days on
    /// site it counts as nothing, so each weekday with hours has a block, and none vanishes from a
    /// grid that is still open when they end.
    var isWorked: Bool {
        guard let kind else { return weekday.isWorkingDay && hours > 0 }
        return isOnSite || kind == .recorded(.atHome)
    }
}

extension StripScale {
    /// Returns the middle of a weekday in the grid of days, Monday on top.
    func level(of weekday: Weekday) -> Double {
        base - row * Double(Design.Open.workingDays - weekday.rawValue) + row.half
    }
}
