import CoreGraphics
import HoursScreen

/// Where the column of a week lies: the days on site at its foot and those at home above them.
struct ColumnBoxes: Equatable {
    /// The days on site, or all days where nothing tells them apart, or nil without any.
    let site: CGRect?
    /// The days at home, or nil without any.
    let home: CGRect?

    /// Whether both parts meet, so that their corners are less round there.
    var isParted: Bool { site != nil && home != nil }

    /// Creates the boxes of a week around the middle of its column.
    ///
    /// Without hours there are none. A few minutes are as high as one can see.
    init(_ line: WeekLine, around middle: Double, on grid: PixelGrid) {
        typealias Design = WeeksDesign.Column
        let left = grid.edge(near: middle - Design.width.half)
        let width = grid.width(Design.width)
        let foot = grid.edge(near: Design.foot)
        func box(from top: Double, to foot: Double) -> CGRect {
            CGRect(x: left, y: top, width: width, height: foot - top)
        }

        guard line.filled > 0 else {
            (site, home) = (nil, nil)
            return
        }
        let top = min(grid.edge(near: WeeksDesign.top(of: line.filled)), foot - Design.least)
        let part = (line.onSite ?? line.filled) / line.filled
        let cut = grid.edge(near: foot - (foot - top) * part)
        let half = Design.gap.half
        let hasBoth = cut - half - top >= Design.least && foot - cut - half >= Design.least
        if hasBoth {
            site = box(from: grid.edge(near: cut + half), to: foot)
            home = box(from: top, to: grid.edge(near: cut - half))
        } else {
            // The smaller part would not be seen, so the larger one is the whole column.
            let isOnSite = part >= 1.0.half
            site = isOnSite ? box(from: top, to: foot) : nil
            home = isOnSite ? nil : box(from: top, to: foot)
        }
    }
}
