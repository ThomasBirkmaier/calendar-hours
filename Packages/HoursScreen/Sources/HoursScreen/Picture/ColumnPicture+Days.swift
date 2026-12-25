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
            .flatMap { blocks(of: $0, from: foot, Corners(upper: radius, lower: 0)) }
    }

    /// Returns the blocks of the days with hours from the foot of the column to its top.
    private func stackedBlocks() -> [DayBlock] {
        let gap = scale.gap
        return column.stack.flatMap { entry in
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
            return blocks(of: entry, from: box, Corners(upper: radius, lower: radius * below))
        }
    }

    /// Returns the block of a day that has a place in the column.
    ///
    /// A day that has a way of its own only in part, because it is turning into another one, is
    /// there twice: on this way, and fading over at its beginning or its end.
    private func blocks(
        of entry: WeekColumn.Entry,
        from box: Box,
        _ corners: Corners,
    ) -> [DayBlock] {
        let (look, stands) = (entry.look, column.stands(entry))
        let passed = Foundation.pow(share.turning, Design.Column.passing)
        // At both ends of the way it has only one place.
        let passing = passed < 1 ? column.passing(entry) : 1
        // A block that comes grows in the column. In the grid it has its height, so it fades there.
        let there = share > look.block ? look.block / share : 1
        let moving = there * 1.0.mixed(with: look.stays, share) * stands
        // One without hours has no way and comes only when the others have come into the grid.
        let waiting = share.rounded() * look.block * look.stays * (1 - stands)
        let fading = (moving * passing + waiting) * passed
        let end = block(of: entry, from: box, corners, part: share.rounded(), fading)
        guard passing < 1 else { return [end] }
        // Where both lie on one another, as much is seen as of one.
        let way = moving * (1 - passing) / (1 - fading)
        return [block(of: entry, from: box, corners, part: share, way)]
            + (passing > 0 ? [end] : [])
    }

    /// Returns the block of a day a part of the way from its place in the column into the grid.
    ///
    /// While the day turns from home to on site it is there twice, in both forms.
    private func block(
        of entry: WeekColumn.Entry,
        from box: Box,
        _ corners: Corners,
        part: Double,
        _ opacity: Double,
    ) -> DayBlock {
        let low = 1.0.mixed(with: Design.Column.homeInYear, scale.melting)
        let height = cell.height * low.mixed(with: 1, entry.look.filled)
        let round = corner(of: height)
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
        let marks = entry.forms.map { isFilled, part in
            self.block(place, rounded, isFilled: isFilled, near: near).faded(to: opacity * part)
        }
        return DayBlock(entry: entry, box: place, opacity: opacity, marks: marks)
    }

    /// Returns the corner of a day in the grid with a height.
    private func corner(of height: Double) -> Double {
        let widest = min(Design.Column.cellRadius, cell.width * Design.Column.roundest)
        let ratio = scale.space.canvas.cellOverRadius
        return ratio > 0 ? min(widest, height / ratio) : widest
    }

    /// Returns the dot of a weekday that has no block in the grid, or nil for every other day.
    private func dot(of entry: WeekColumn.Entry) -> Mark? {
        let look = entry.look
        guard look.dot > 0 else { return nil }
        let radius = scale.grown(Design.Column.dot, over: Design.Column.outlineGrows)
        // The date of a day off with work stands beside its dot, which makes room for it.
        let aside =
            scale.grown(0...Design.Grid.dotAside, over: Design.Grid.datesFit)
            * look.dated * (1 - scale.datesGo)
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
    /// The space between two days of a week.
    ///
    /// In a wide window it has whole pixels. So between two days there always is at least one, and
    /// everywhere as many.
    var gap: Double {
        let space = grown(Design.Column.gap, over: Design.Column.gapGrows)
        return space.mixed(with: pixels.width(space), self.space.wide)
    }

    /// How far the dates in the grid have gone in a year of a wide window, from 0 to 1.
    ///
    /// They would have room there, but a year is a pattern.
    var datesGo: Double { year.part(of: Design.WideYear.datesGo) * space.wide }

    /// Returns the middle of a weekday in the grid of days, Monday on top.
    func level(of weekday: Weekday) -> Double {
        base - row * Double(Design.Open.workingDays - weekday.rawValue) + row.half
    }
}
