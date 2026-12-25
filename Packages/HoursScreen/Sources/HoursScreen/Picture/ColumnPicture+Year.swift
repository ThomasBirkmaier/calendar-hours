extension ColumnPicture {
    /// Returns the week as one bar: the days on site as one block and those at home as another one
    /// above it, or all of them as one block when they are alike.
    ///
    /// The bar is as high as the column of the days, so nothing moves when they melt. All bars are
    /// equally wide on the pixels of the screen, because one more or less is seen among so many.
    func barMarks() -> [Mark] {
        let width = scale.pixels.width(scale.width - Design.Column.barSides)
        var foot = scale.base
        return [true, false]
            .compactMap { isFilled in
                let hours = column.days.reduce(0) { $0 + $1.hours * $1.part(isFilled: isFilled) }
                let height = scale.height(of: hours)
                guard height > 0 else { return nil }
                let least = Design.Column.leastBlock
                // Between both lies a gap, which a short block does not give.
                let below = isFilled ? 0 : column.filled
                let gap = min(least, max(height - least, 0)) * below
                foot -= height
                return block(
                    Box(left: middle - width.half, top: foot, width: width, height: height - gap),
                    Corners(upper: radius, lower: radius * below),
                    isFilled: isFilled,
                    near: nearness.week(number),
                )
            }
    }
}
