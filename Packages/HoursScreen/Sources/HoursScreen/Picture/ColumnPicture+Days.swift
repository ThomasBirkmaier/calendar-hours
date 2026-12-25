import Foundation
import HoursCore

extension ColumnPicture {
    /// How far the hours have turned into days, from 0 to 1.
    private var share: Double { scale.share }
    /// The width of every block in the column.
    private var width: Double { scale.columnWidth }
    /// The size of a day on site in the grid.
    private var cell: (width: Double, height: Double) {
        let most = Design.Column.largestCell
        return (min(width, most.width), min(scale.row - Design.Column.rowGap, most.height))
    }

    /// Returns a mark for each day, what lies behind first.
    func dayMarks() -> [Mark] {
        let blocks = blocks()
        // A day that passes others on its way into the grid does so behind them.
        let days = [true, false]
            .flatMap { passes in blocks.filter { (column.passing($0.entry) > 0) == passes } }
        return days.flatMap(\.marks) + column.days.compactMap(dot)
    }

    /// Returns the blocks of all days that have one in the column or in the grid.
    func blocks() -> [DayBlock] {
        // A day without hours is seen only once it is in its place in the grid.
        let foot = Box(left: middle - width.half, top: scale.base, width: width, height: 0)
        return stackedBlocks()
            + (share.rounded() > 0 ? column.idle : [])
            .map { block(of: $0, from: foot, Corners(upper: radius, lower: 0)) }
    }

    /// Returns the blocks of the days with hours from the foot of the column to its top.
    private func stackedBlocks() -> [DayBlock] {
        let gap = scale.grown(Design.Column.gap, over: Design.Column.gapGrows)
        return column.stack.map { entry in
            let height = scale.height(of: entry.hours)
            let top = scale.base - scale.height(of: column.hours(below: entry)) - height
            // Only between two days there is a gap, and a short day gives less to it.
            let side = min(gap, max(height - Design.Column.leastBlock, 0)).half
            let above = side * column.neighbour(of: entry, isBelow: false)
            let below = column.neighbour(of: entry, isBelow: true)
            let box = Box(
                left: middle - width.half,
                top: top + above,
                width: width,
                height: height - above - side * below,
            )
            return block(of: entry, from: box, Corners(upper: radius, lower: radius * below))
        }
    }

    /// Returns the block of a day that has a place in the column.
    ///
    /// While the day turns from home to on site it is there twice, in both forms.
    private func block(
        of entry: WeekColumn.Entry,
        from box: Box,
        _ corners: Corners,
    ) -> DayBlock {
        // Such a day fades over instead, and changes its place while it cannot be seen.
        let part = share.mixed(with: share.rounded(), column.passing(entry))
        let low = 1.0.mixed(with: Design.Column.homeInYear, scale.year)
        let height = cell.height * low.mixed(with: 1, entry.look.filled)
        let round = min(Design.Column.cellRadius, cell.width * Design.Column.roundest)
        let place = Box(
            left: box.left.mixed(with: middle - cell.width.half, part),
            top: box.top.mixed(with: scale.level(of: entry.weekday) - height.half, part),
            width: box.width.mixed(with: cell.width, part),
            height: box.height.mixed(with: height, part),
        )
        let rounded = Corners(
            upper: corners.upper.mixed(with: round, part),
            lower: corners.lower.mixed(with: round, part),
        )
        let near = nearness.day(entry.weekday, in: number)
        let opacity = opacity(of: entry)
        let marks = entry.forms.map { isFilled, part in
            block(place, rounded, isFilled: isFilled, near: near).faded(to: opacity * part)
        }
        return DayBlock(entry: entry, box: place, opacity: opacity, marks: marks)
    }

    /// Returns how much is seen of the block of a day.
    private func opacity(of entry: WeekColumn.Entry) -> Double {
        let look = entry.look
        let passed = Foundation.pow(share.turning, Design.Column.passing)
        // A block that comes grows in the column. In the grid it has its height, so it fades there.
        let there = share > look.block ? look.block / share : 1
        let moving =
            there * 1.0.mixed(with: look.stays, share)
            * 1.0.mixed(with: passed, column.passing(entry))
        // One without hours has no way and comes only when the others have come into the grid.
        let waiting = share.rounded() * passed * look.block * look.stays
        // In the order of the week nothing lies in its way, so it goes as soon as it has any.
        let goes = column.isInOrder && entry.hours > 0
        return waiting.mixed(with: moving, goes ? 1 : look.stands)
    }

    /// Returns the dot of a weekday that has no block in the grid, or nil for every other day.
    private func dot(of entry: WeekColumn.Entry) -> Mark? {
        let look = entry.look
        guard look.dot > 0 else { return nil }
        let radius = scale.grown(Design.Column.dot, over: Design.Column.outlineGrows)
        // The date of a day off with work stands beside its dot, which makes room for it.
        let aside = scale.grown(0...Design.Grid.dotAside, over: Design.Grid.datesFit) * look.dated
        let dot = Mark.Dot(
            middle: Spot(left: middle - aside, top: scale.level(of: entry.weekday)),
            radius: Design.Column.smallDot.mixed(with: radius, look.off),
            outline: nil,
        )
        // An empty day stands back, wherever it is.
        return Mark(form: .dot(dot), tone: .siteAway, opacity: share * look.dot)
            .turned(to: .soft, look.off * nearness.day(entry.weekday, in: number))
    }
}

extension WeekColumn.Entry {
    /// The day in the form of one on site and of one at home, and how much is seen of each, as far
    /// as it is seen at all.
    var forms: [(isFilled: Bool, part: Double)] {
        [(true, part(isFilled: true)), (false, part(isFilled: false))].filter { $0.part > 0 }
    }

    /// Returns how much of the day is seen in the form of one on site or of one at home.
    func part(isFilled: Bool) -> Double { isFilled ? look.filled : 1 - look.filled }
}

extension StripScale {
    /// Returns the middle of a weekday in the grid of days, Monday on top.
    func level(of weekday: Weekday) -> Double {
        base - row * Double(Design.Open.workingDays - weekday.rawValue) + row.half
    }
}
