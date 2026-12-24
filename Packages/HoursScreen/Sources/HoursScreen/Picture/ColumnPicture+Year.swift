extension ColumnPicture {
    /// Returns the week as one bar: the days on site as one block and those at home as another one
    /// above it.
    ///
    /// The bar is as high as the column of the days, so nothing moves when they melt. All bars are
    /// equally wide on the pixels of the screen, because one more or less is seen among so many.
    func barMarks() -> [Mark] {
        let width = scale.pixels.width(scale.width - Design.Column.barSides)
        var foot = scale.base
        return [true, false]
            .compactMap { isOnSite in
                let days = column.stack.filter { ($0.kind == .onSite) == isOnSite }
                let height = scale.height(of: days.reduce(0) { $0 + $1.hours })
                guard height > 0 else { return nil }
                let least = Design.Column.leastBlock
                // Between both lies a gap, which a short block does not give.
                let gap = foot < scale.base ? min(least, max(height - least, 0)) : 0
                let isLowest = foot == scale.base
                foot -= height
                return block(
                    Box(left: middle - width.half, top: foot, width: width, height: height - gap),
                    Corners(upper: radius, lower: isLowest ? 0 : radius),
                    isOnSite: isOnSite,
                    near: nearness.week(number),
                )
            }
    }
}
