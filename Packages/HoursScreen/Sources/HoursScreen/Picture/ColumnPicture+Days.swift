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
            .flatMap { passes in blocks.filter { column.passes($0.entry) == passes } }
        return days.map(\.mark) + column.days.compactMap(dot)
    }

    /// Returns the blocks of all days that have one in the column or in the grid.
    func blocks() -> [DayBlock] {
        // A day without hours is seen only once it is in its place in the grid.
        let foot = Box(left: middle - width.half, top: scale.base, width: width, height: 0)
        return stackedBlocks()
            + (share.rounded() > 0 ? column.idle : [])
            .map { block(of: $0, from: foot, isLowest: true) }
    }

    /// Returns the blocks of the days with hours from the foot of the column to its top.
    private func stackedBlocks() -> [DayBlock] {
        let stack = column.stack
        let gap = scale.grown(Design.Column.gap, over: Design.Column.gapGrows)
        var foot = scale.base
        return stack.enumerated()
            .map { index, entry in
                let height = scale.height(of: entry.hours)
                foot -= height
                // Only between two days there is a gap, and a short day gives less to it.
                let side = min(gap, max(height - Design.Column.leastBlock, 0)).half
                let above = index + 1 < stack.count ? side : 0
                let below = index > 0 ? side : 0
                let box = Box(
                    left: middle - width.half,
                    top: foot + above,
                    width: width,
                    height: height - above - below,
                )
                return block(of: entry, from: box, isLowest: index == 0)
            }
    }

    /// Returns the block of a day that has a place in the column.
    private func block(
        of entry: WeekColumn.Entry,
        from box: Box,
        isLowest: Bool,
    ) -> DayBlock {
        // Such a day fades over instead, and changes its place while it cannot be seen.
        let passes = column.passes(entry)
        let part = passes ? share.rounded() : share
        let low = entry.isOnSite ? 1 : 1.0.mixed(with: Design.Column.homeInYear, scale.year)
        let height = cell.height * low
        let round = min(Design.Column.cellRadius, cell.width * Design.Column.roundest)
        let place = Box(
            left: box.left.mixed(with: middle - cell.width.half, part),
            top: box.top.mixed(with: scale.level(of: entry.weekday) - height.half, part),
            width: box.width.mixed(with: cell.width, part),
            height: box.height.mixed(with: height, part),
        )
        let mark = block(
            place,
            Corners(
                upper: radius.mixed(with: round, part),
                lower: (isLowest ? 0 : radius).mixed(with: round, part),
            ),
            isOnSite: entry.isOnSite,
            near: nearness.day(entry.weekday, in: number),
        )
        let seen =
            (passes ? Foundation.pow(share.turning, Design.Column.passing) : 1)
            * (entry.isWorked ? 1 : 1 - share)
        return DayBlock(entry: entry, box: place, mark: mark.faded(to: seen))
    }

    /// Returns the dot of a weekday that has no block in the grid, or nil for every other day.
    private func dot(of entry: WeekColumn.Entry) -> Mark? {
        guard column.knowsDaysOff, entry.weekday.isWorkingDay, !entry.isWorked
        else { return nil }
        let radius = scale.grown(Design.Column.dot, over: Design.Column.outlineGrows)
        // The date of a day off with work stands beside its dot, which makes room for it.
        let aside =
            entry.isOffWithWork
            ? scale.grown(0...Design.Grid.dotAside, over: Design.Grid.datesFit) : 0
        let dot = Mark.Dot(
            middle: Spot(left: middle - aside, top: scale.level(of: entry.weekday)),
            radius: entry.isOff ? radius : Design.Column.smallDot,
            outline: nil,
        )
        // An empty day stands back, wherever it is.
        return Mark(form: .dot(dot), tone: .siteAway, opacity: share)
            .turned(to: .soft, entry.isOff ? nearness.day(entry.weekday, in: number) : 0)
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

    /// Whether the day is off and has hours all the same.
    var isOffWithWork: Bool { isOff && !isWorked && hours > 0 }
}

extension StripScale {
    /// Returns the middle of a weekday in the grid of days, Monday on top.
    func level(of weekday: Weekday) -> Double {
        base - row * Double(Design.Open.workingDays - weekday.rawValue) + row.half
    }
}
