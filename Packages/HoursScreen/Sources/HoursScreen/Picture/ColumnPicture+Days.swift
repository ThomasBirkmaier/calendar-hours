import Foundation
import HoursCore

extension ColumnPicture {
    /// How far the hours have turned into days, from 0 to 1.
    private var share: Double { scale.share }
    /// The width of every block in the column.
    private var width: Double {
        scale.width - scale.grown(Design.Column.sides, over: Design.Column.sidesGrow)
    }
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
            .flatMap { passes in blocks.filter { (column.passing($0.day) > 0) == passes } }
        return days.flatMap(\.marks) + column.days.compactMap(dot)
    }

    /// Returns the blocks of the days with hours from the foot of the column to its top.
    private func blocks() -> [(day: WeekColumn.Entry, marks: [Mark])] {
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
            let corners = Corners(upper: radius, lower: radius * below)
            return (entry, blocks(of: entry, from: box, corners))
        }
    }

    /// Returns the block of a day that has a place in the column.
    ///
    /// While the day turns from home to on site it is there twice, in both forms.
    private func blocks(
        of entry: WeekColumn.Entry,
        from box: Box,
        _ corners: Corners,
    ) -> [Mark] {
        // Such a day fades over instead, and changes its place while it cannot be seen.
        let part = share.mixed(with: share.rounded(), column.passing(entry))
        let low = 1.0.mixed(with: Design.Column.homeInYear, scale.year)
        let height = cell.height * low.mixed(with: 1, entry.look.onSite)
        let round = min(Design.Column.cellRadius, cell.width * Design.Column.roundest)
        let moved = Box(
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
        return [true, false]
            .filter { entry.part(isOnSite: $0) > 0 }
            .map { isOnSite in
                block(moved, rounded, isOnSite: isOnSite, near: near)
                    .faded(to: opacity(of: entry) * entry.part(isOnSite: isOnSite))
            }
    }

    /// Returns how much is seen of the block of a day.
    private func opacity(of entry: WeekColumn.Entry) -> Double {
        // A block that comes grows in the column. In the grid it has its height, so it fades there.
        let there = share > entry.look.block ? entry.look.block / share : 1
        let passed = Foundation.pow(abs(share + share - 1), Design.Column.passing)
        return there * 1.0.mixed(with: entry.look.stays, share)
            * 1.0.mixed(with: passed, column.passing(entry))
    }

    /// Returns the dot of a weekday that has no block in the grid, or nil for every other day.
    private func dot(of entry: WeekColumn.Entry) -> Mark? {
        let look = entry.look
        guard look.dot > 0 else { return nil }
        let radius = scale.grown(Design.Column.dot, over: Design.Column.outlineGrows)
        let dot = Mark.Dot(
            middle: Spot(left: middle, top: scale.level(of: entry.weekday)),
            radius: Design.Column.smallDot.mixed(with: radius, look.off),
            outline: nil,
        )
        // An empty day stands back, wherever it is.
        return Mark(form: .dot(dot), tone: .siteAway, opacity: share * look.dot)
            .turned(to: .soft, look.off * nearness.day(entry.weekday, in: number))
    }
}

extension WeekColumn.Entry {
    /// Returns how much of the day is seen as one on site or as one at home.
    func part(isOnSite: Bool) -> Double { isOnSite ? look.onSite : 1 - look.onSite }
}

extension StripScale {
    /// Returns the middle of a weekday in the grid of days, Monday on top.
    func level(of weekday: Weekday) -> Double {
        base - row * Double(Design.Open.workingDays - weekday.rawValue) + row.half
    }
}
